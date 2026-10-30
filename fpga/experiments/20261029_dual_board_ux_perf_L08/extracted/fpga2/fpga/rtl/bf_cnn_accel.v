// r13 correctness-first, weight-stationary SIMD CNN engine.
// Full Conv (groups=1), multiplier-1 DW, Add and Clip; HWC, original BFB weights.
// CPU submits one descriptor per layer, never a MAC loop. Not a burst/tile DMA.
// Control port: words 0 ID,1 start,2 status,3 error,4 cycles,5 useful MAC,
// 6 read-line count,7 write-line count,16..42 descriptor. Byte addresses in DDR.
// TD SWUG106 section 4.2.19: reserve DSPs for MAC/quantization, not addresses.
module bf_cnn_accel #(parameter LANES=16,parameter MAX_K=2048,parameter [31:0] WATCHDOG=32'd3000000000)(
 input clk,input resetn,input csr_we,input [5:0] csr_word,input [31:0] csr_wdata,
 output reg [31:0] csr_rdata,output busy,output fault,
 output line_req,output line_write,output [25:0] line_addr,output [127:0] line_data,
 input line_done,input [127:0] line_result,input line_error
);
 localparam IDLE=0,CHECK=1,W_REQ=2,W_WAIT=3,W_SAVE=4,P_REQ=5,P_WAIT=6,
 PIX=7,X_REQ=8,X_WAIT=9,X2_REQ=10,X2_WAIT=11,MAC=12,Q_REQ=13,Q_WAIT=14,
 STORE=15,STORE_WAIT=16,FLUSH=17,FLUSH_WAIT=18,E_REQ=19,E_WAIT=20,
 EB_REQ=21,EB_WAIT=22,FAIL=23,V_A=24,V_AWAIT=25,V_B=26,V_BWAIT=27,V_INIT=28,V_RUN=29,V_STORE=30,V_WAIT=31,
 X_ROW=32,X_ADDR=33,SIZES=34,VALIDATE=35;
 reg [5:0] state;reg [31:0] cfg[0:26];reg fatal;reg finished;reg [31:0] error_code,ticks,mac_count;
 // CHECK bounds these counters; do not pay for 32-bit increment/mux trees.
 reg [10:0] ob,ci;reg [4:0] lane,valid_lanes;
 reg [$clog2(MAX_K)-1:0] wi,ki;reg [2:0] ky,kx;reg [7:0] y,x;
 reg [31:0] idx,kterms;reg depthwise;
 reg [1:0] param_sel;reg [31:0] mem_address;reg [7:0] weight_value;
 reg [127:0] weight_line;reg [4:0] weight_left;
 reg [127:0] read_cache,va,vb,vo;reg [21:0] read_tag;reg read_valid;
 reg [4:0] issued,collected,vcount;reg [1:0] phase;
 reg signed [31:0] first[0:15];
 reg [31:0] input_address;reg is_inside;
 wire conv_vector=(LANES==16)&&cfg[13][3:0]==0&&cfg[3][3:0]==0;
 wire elem_vector=cfg[1][3:0]==0&&cfg[3][3:0]==0&&(cfg[0]!=2||cfg[2][3:0]==0);
 wire [31:0] next_input_address=input_address+1'b1;
 wire fast_mac=!depthwise&&is_inside&&ci+1<cfg[10]&&read_valid&&read_tag==next_input_address[25:4];
 reg [127:0] low_line;reg [127:0] inputs;reg signed [31:0] scalar,add_first;
 reg [7:0] store_byte;reg [1:0] qmode;
 reg signed [31:0] bias[0:LANES-1],mult[0:LANES-1];reg [5:0] shifts[0:LANES-1];
 reg signed [31:0] acc[0:LANES-1];wire signed [7:0] weight_q[0:LANES-1];
 wire signed [15:0] mac_product[0:LANES-1];
 genvar g;
 generate for(g=0;g<LANES;g=g+1)begin:wbanks
  (* dsp_style="yes" *) wire signed [15:0] product;
  assign product=$signed(inputs[g*8+:8])*$signed(weight_q[g]);
  assign mac_product[g]=product;
  (* ram_style="bram" *) reg signed [7:0] weights[0:MAX_K-1];
  reg signed [7:0] wq;
  always @(posedge clk)begin
   wq<=weights[(state==MAC&&ki+1<kterms)?(ki[$clog2(MAX_K)-1:0]+1'b1):ki[$clog2(MAX_K)-1:0]];
   if(resetn&&state==W_SAVE&&lane==g)weights[wi[$clog2(MAX_K)-1:0]]<=weight_value;
  end
  assign weight_q[g]=wq;
 end endgenerate
 // CHECK enforces spatial dimensions <=192, channels <=1024, stride 1/2,
 // kernels/padding <=7. Break the old chained wide-multiply -> cache-hit ->
 // input-register-enable path. Only kernel-coordinate changes need two cycles;
 // successive ordinary-convolution channels use the pointer increment fast path.
 wire signed [10:0] iy=$signed(cfg[16]==2?{2'b0,y[7:0],1'b0}:{3'b0,y[7:0]})+$signed({8'b0,ky[2:0]})-$signed({8'b0,cfg[18][2:0]});
 wire signed [10:0] ix=$signed(cfg[17]==2?{2'b0,x[7:0],1'b0}:{3'b0,x[7:0]})+$signed({8'b0,kx[2:0]})-$signed({8'b0,cfg[19][2:0]});
 reg signed [19:0] input_pixel;

 (* dsp_style="no" *) wire signed [19:0] input_row_product=iy*$signed({1'b0,cfg[9][7:0]});
 (* dsp_style="no" *) wire signed [31:0] input_byte_offset=input_pixel*$signed({1'b0,cfg[10][10:0]});
 (* dsp_style="no" *) wire [15:0] output_row_product=y[7:0]*cfg[12][7:0];
 wire [15:0] output_pixel=output_row_product+x[7:0];
 (* dsp_style="no" *) wire [26:0] output_offset=output_pixel*cfg[13][10:0];
 wire [31:0] output_address=cfg[3]+output_offset+ob+lane;
 wire [11:0] weight_channel={1'b0,ob[10:0]}+{7'b0,lane[4:0]};
 (* dsp_style="no" *) wire [23:0] weight_offset=weight_channel*kterms[11:0];
 // Dimension limits are checked BEFORE these narrowed products are used.
 // 192*192 fits 16 bits; its product with 1024 fits 26; 7*7*1024 fits 16.
 reg [15:0] input_plane,output_plane;reg [5:0] kernel_plane;
 reg [31:0] elements,input_elements,kernel_terms;
 (* dsp_style="no" *) wire [15:0] input_plane_product=cfg[8][7:0]*cfg[9][7:0];
 (* dsp_style="no" *) wire [15:0] output_plane_product=cfg[11][7:0]*cfg[12][7:0];
 (* dsp_style="no" *) wire [5:0] kernel_plane_product=cfg[14][2:0]*cfg[15][2:0];
 (* dsp_style="no" *) wire [25:0] input_elements_product=input_plane*cfg[10][10:0];
 (* dsp_style="no" *) wire [25:0] output_elements_product=output_plane*cfg[13][10:0];
 wire [10:0] kernel_channels=(cfg[20]==cfg[10]&&cfg[13]==cfg[10])?11'd1:cfg[10][10:0];
 (* dsp_style="no" *) wire [15:0] kernel_terms_product=kernel_plane*kernel_channels;
 (* dsp_style="no" *) wire [26:0] weight_bytes=cfg[13][10:0]*kernel_terms[15:0];
 reg mem_req;reg [1:0] mem_op;reg [25:0] mem_addr;reg [7:0] mem_byte;reg [127:0] mem_vector;reg [15:0] mem_mask;
 wire mem_done,mem_fault;wire [127:0] mem_result;wire [31:0] read_lines,write_lines;
 bf_accel_mem memory(.clk(clk),.resetn(resetn),.req(mem_req),.op(mem_op),.addr(mem_addr),.data(mem_byte),.vector_data(mem_vector),.vector_mask(mem_mask),
  .done(mem_done),.result(mem_result),.fault(mem_fault),.line_req(line_req),.line_write(line_write),
  .line_addr(line_addr),.line_data(line_data),.line_done(line_done),.line_result(line_result),.line_error(line_error),
  .read_lines(read_lines),.write_lines(write_lines));
 reg qvalid;reg signed [31:0] qvalue;reg [31:0] qmult;reg [5:0] qshift;wire qdone;wire signed [31:0] qresult;
 bf_requant_pipe quant(.clk(clk),.resetn(resetn),.in_valid(qvalid),.value(qvalue),.multiplier(qmult),.shift(qshift),.out_valid(qdone),.result(qresult));
 wire [31:0] read_word=mem_result>>(8*mem_address[3:0]);
 wire signed [63:0] read_signed={{32{read_word[31]}},read_word};
 wire [63:0] bias_bound=(read_signed<0?-read_signed:read_signed)+({32'b0,kterms}<<14);
 wire signed [63:0] add_sum={{32{add_first[31]}},add_first}+{{32{qresult[31]}},qresult};
 function [7:0] clamp;
  input signed [63:0] v;
  begin clamp=v<$signed(cfg[21])?cfg[21][7:0]:(v>$signed(cfg[22])?cfg[22][7:0]:v[7:0]);end
 endfunction
 function span_ok;
  input [31:0] base;input [31:0] length;
  begin span_ok=base<32'h04000000&&length<=32'h04000000-base;end
 endfunction
 function overlap;
  input [31:0] a;input [31:0] an;input [31:0] b;input [31:0] bn;
  begin overlap=(a<b+bn)&&(b<a+an);end
 endfunction
 assign busy=state!=IDLE;assign fault=mem_fault|fatal;
 always @*begin
  csr_rdata=0;
  case(csr_word)
   0:csr_rdata=32'h42464131;
   2:csr_rdata={28'b0,mem_fault,(error_code!=0),finished,busy};
   3:csr_rdata=error_code;4:csr_rdata=ticks;5:csr_rdata=mac_count;
   6:csr_rdata=read_lines;7:csr_rdata=write_lines;
   8:csr_rdata=LANES;9:csr_rdata=MAX_K;
   default:if(csr_word>=16&&csr_word<=42)csr_rdata=cfg[csr_word-16];
  endcase
 end
 integer i;
 always @(posedge clk)begin
  mem_req<=0;qvalid<=0;
  if(!resetn)begin
   read_cache<=0;read_tag<=0;read_valid<=0;va<=0;vb<=0;vo<=0;issued<=0;collected<=0;vcount<=0;phase<=0;mem_vector<=0;mem_mask<=0;
   input_pixel<=0;input_address<=0;is_inside<=0;
   input_plane<=0;output_plane<=0;kernel_plane<=0;elements<=0;input_elements<=0;kernel_terms<=0;
   for(i=0;i<16;i=i+1)first[i]<=0;
   fatal<=0;state<=IDLE;finished<=0;error_code<=0;ticks<=0;mac_count<=0;mem_req<=0;mem_op<=0;mem_addr<=0;mem_byte<=0;
   ob<=0;lane<=0;wi<=0;ki<=0;ky<=0;kx<=0;ci<=0;y<=0;x<=0;idx<=0;kterms<=0;valid_lanes<=0;depthwise<=0;
   param_sel<=0;mem_address<=0;weight_value<=0;weight_line<=0;weight_left<=0;low_line<=0;inputs<=0;scalar<=0;add_first<=0;store_byte<=0;qmode<=0;
   qvalid<=0;qvalue<=0;qmult<=0;qshift<=0;
   for(i=0;i<27;i=i+1)cfg[i]<=0;
   for(i=0;i<LANES;i=i+1)begin bias[i]<=0;mult[i]<=0;shifts[i]<=0;acc[i]<=0;end
  end else begin
   if(csr_we&&!busy&&csr_word>=16&&csr_word<=42)cfg[csr_word-16]<=csr_wdata;
   if(busy)ticks<=ticks+1'b1;
   case(state)
    IDLE:if(csr_we&&csr_word==1&&csr_wdata[0])begin
     read_valid<=0;finished<=0;error_code<=0;ticks<=0;mac_count<=0;ob<=0;lane<=0;wi<=0;idx<=0;y<=0;x<=0;state<=CHECK;
    end
    CHECK:begin
     valid_lanes<=cfg[13]<LANES?cfg[13]:LANES;
     if(mem_fault||fatal)begin error_code<=4;state<=FAIL;end
     else if(cfg[0]<1||cfg[0]>3||!cfg[8]||!cfg[9]||!cfg[10]||!cfg[11]||!cfg[12]||!cfg[13]||
       cfg[8]>192||cfg[9]>192||cfg[11]>192||cfg[12]>192||cfg[10]>1024||cfg[13]>1024||
       $signed(cfg[21])< -127||$signed(cfg[22])>127||$signed(cfg[21])>$signed(cfg[22]))begin error_code<=1;state<=FAIL;end
     else begin
      input_plane<=input_plane_product;output_plane<=output_plane_product;kernel_plane<=kernel_plane_product;state<=SIZES;
     end
    end
    SIZES:begin
     input_elements<=input_elements_product;elements<=output_elements_product;kernel_terms<=kernel_terms_product;state<=VALIDATE;
    end
    VALIDATE:begin
     kterms<=kernel_terms;depthwise<=cfg[20]==cfg[10]&&cfg[13]==cfg[10];
     if(!span_ok(cfg[1],input_elements)||!span_ok(cfg[3],elements)||
       overlap(cfg[1],input_elements,cfg[3],elements))begin error_code<=1;state<=FAIL;end
     else if(cfg[0]==1)begin
      if(!cfg[14]||!cfg[15]||cfg[14]>7||cfg[15]>7||!cfg[16]||!cfg[17]||cfg[16]>2||cfg[17]>2||cfg[18]>7||cfg[19]>7||
       !(cfg[20]==1||(cfg[20]==cfg[10]&&cfg[13]==cfg[10]))||kernel_terms>MAX_K||
       !span_ok(cfg[4],weight_bytes)||!span_ok(cfg[5],cfg[13]*4)||!span_ok(cfg[6],cfg[13]*4)||!span_ok(cfg[7],cfg[13]*4)||
       (|cfg[5][1:0])||(|cfg[6][1:0])||(|cfg[7][1:0]))begin error_code<=2;state<=FAIL;end
      else state<=W_REQ;
     end else if(elements!=input_elements||cfg[23][31]||cfg[24]>62||
       (cfg[0]==2&&(cfg[25][31]||cfg[26]>62||!span_ok(cfg[2],elements)||overlap(cfg[2],elements,cfg[3],elements))))begin error_code<=2;state<=FAIL;end
     else state<=elem_vector?V_A:E_REQ;
    end
    W_REQ:begin mem_address<=cfg[4]+weight_offset+wi;mem_addr<=cfg[4]+weight_offset+wi;mem_op<=0;mem_req<=1;state<=W_WAIT;end
    // Consume the rest of this returned DDR line locally, one RAM write/clock.
    // The old path requested the same cached line again for every single byte.
    // Stop at BOTH the line boundary and the channel's K boundary (tail-safe).
    W_WAIT:if(mem_done)begin
     weight_value<=mem_result>>(8*mem_address[3:0]);
     weight_line<=mem_result>>(8*mem_address[3:0]);
     weight_left<=5'd16-{1'b0,mem_address[3:0]};state<=W_SAVE;
    end
    W_SAVE:begin
     if(wi+1<kterms)begin
      wi<=wi+1'b1;
      if(weight_left>1)begin weight_value<=weight_line[15:8];weight_line<=weight_line>>8;weight_left<=weight_left-1'b1;end
      else state<=W_REQ;
     end
     else begin wi<=0;if(lane+1<valid_lanes)begin lane<=lane+1'b1;state<=W_REQ;end
      else begin lane<=0;param_sel<=0;state<=P_REQ;end end
    end
    P_REQ:begin mem_address<=cfg[5+param_sel]+(ob+lane)*4;mem_addr<=cfg[5+param_sel]+(ob+lane)*4;mem_op<=0;mem_req<=1;state<=P_WAIT;end
    P_WAIT:if(mem_done)begin
     if((param_sel==0&&bias_bound>64'd2147483647)||(param_sel==1&&read_word[31])||(param_sel==2&&read_word>62))begin error_code<=3;state<=FAIL;end
     else begin
      if(param_sel==0)bias[lane]<=read_word;else if(param_sel==1)mult[lane]<=read_word;else shifts[lane]<=read_word[5:0];
      if(param_sel<2)begin param_sel<=param_sel+1'b1;state<=P_REQ;end
      else begin param_sel<=0;if(lane+1<valid_lanes)begin lane<=lane+1'b1;state<=P_REQ;end
       else begin lane<=0;x<=0;y<=0;state<=PIX;end end
     end
    end
    PIX:begin for(i=0;i<LANES;i=i+1)acc[i]<=bias[i];ki<=0;ky<=0;kx<=0;ci<=0;state<=X_ROW;end
    X_ROW:begin
     input_pixel<=input_row_product+ix;
     is_inside<=(iy>=0)&&(ix>=0)&&(iy<$signed(cfg[8]))&&(ix<$signed(cfg[9]));
     state<=X_ADDR;
    end
    X_ADDR:begin input_address<=cfg[1]+input_byte_offset+(depthwise?ob:ci);state<=X_REQ;end
    X_REQ:begin
     if(!is_inside)begin inputs<=0;state<=MAC;end
     else if(read_valid&&read_tag==input_address[25:4]&&(!depthwise||input_address[3:0]+valid_lanes<=16))begin
      if(depthwise)inputs<=read_cache>>(8*input_address[3:0]);
      else for(i=0;i<LANES;i=i+1)inputs[i*8+:8]<=read_cache>>(8*input_address[3:0]);
      state<=MAC;
     end else begin mem_address<=input_address;mem_addr<=input_address;mem_op<=0;mem_req<=1;state<=X_WAIT;end
    end
    X_WAIT:if(mem_done)begin
     read_cache<=mem_result;read_tag<=mem_address[25:4];read_valid<=1;
     if(!depthwise)begin for(i=0;i<LANES;i=i+1)inputs[i*8+:8]<=mem_result>>(8*mem_address[3:0]);state<=MAC;end
     else if(mem_address[3:0]+valid_lanes<=16)begin inputs<=mem_result>>(8*mem_address[3:0]);state<=MAC;end
     else begin low_line<=mem_result;state<=X2_REQ;end
    end
    X2_REQ:begin mem_addr<={mem_address[25:4],4'b0}+26'd16;mem_op<=0;mem_req<=1;state<=X2_WAIT;end
    X2_WAIT:if(mem_done)begin inputs<={mem_result,low_line}>>(8*mem_address[3:0]);state<=MAC;end
    MAC:begin
     for(i=0;i<LANES;i=i+1)if(i<valid_lanes)acc[i]<=acc[i]+$signed(mac_product[i]);
     mac_count<=mac_count+valid_lanes;
     if(ki+1==kterms)begin lane<=0;qmode<=0;phase<=0;vcount<=valid_lanes;state<=conv_vector?V_INIT:Q_REQ;end
     else begin
      ki<=ki+1'b1;
      if(!depthwise&&ci+1<cfg[10])begin
       ci<=ci+1'b1;input_address<=next_input_address;
       if(fast_mac)begin
        for(i=0;i<LANES;i=i+1)inputs[i*8+:8]<=read_cache>>(8*next_input_address[3:0]);
        state<=MAC;
       end else state<=X_REQ;
      end else begin
       ci<=0;if(kx+1<cfg[15])kx<=kx+1'b1;else begin kx<=0;ky<=ky+1'b1;end
       state<=X_ROW;
      end
     end
    end
    Q_REQ:begin
     qvalid<=1;
     if(qmode==0)begin qvalue<=acc[lane];qmult<=mult[lane];qshift<=shifts[lane];end
     else begin qvalue<=scalar;qmult<=qmode==1?cfg[23]:cfg[25];qshift<=qmode==1?cfg[24][5:0]:cfg[26][5:0];end
     state<=Q_WAIT;
    end
    Q_WAIT:if(qdone)begin
     if(qmode==1&&cfg[0]==2)begin add_first<=qresult;state<=EB_REQ;end
     else begin store_byte<=qmode==2?clamp(add_sum):clamp({{32{qresult[31]}},qresult});state<=STORE;end
    end
    STORE:begin mem_op<=1;mem_byte<=store_byte;mem_addr<=cfg[0]==1?output_address:cfg[3]+idx;mem_req<=1;state<=STORE_WAIT;end
    STORE_WAIT:if(mem_done)begin
     if(cfg[0]!=1)begin if(idx+1<elements)begin idx<=idx+1'b1;state<=E_REQ;end else state<=FLUSH;end
     else if(lane+1<valid_lanes)begin lane<=lane+1'b1;state<=Q_REQ;end
     else if(x+1<cfg[12])begin x<=x+1'b1;state<=PIX;end
     else if(y+1<cfg[11])begin x<=0;y<=y+1'b1;state<=PIX;end
     else if(ob+LANES<cfg[13])begin
      ob<=ob+LANES;valid_lanes<=cfg[13]-ob-LANES<LANES?cfg[13]-ob-LANES:LANES;lane<=0;wi<=0;state<=W_REQ;
     end else state<=FLUSH;
    end
    E_REQ:begin mem_address<=cfg[1]+idx;mem_addr<=cfg[1]+idx;mem_op<=0;mem_req<=1;state<=E_WAIT;end
    E_WAIT:if(mem_done)begin scalar<=$signed(read_word[7:0]);qmode<=1;state<=Q_REQ;end
    EB_REQ:begin mem_address<=cfg[2]+idx;mem_addr<=cfg[2]+idx;mem_op<=0;mem_req<=1;state<=EB_WAIT;end
    EB_WAIT:if(mem_done)begin scalar<=$signed(read_word[7:0]);qmode<=2;state<=Q_REQ;end
    FLUSH:begin mem_op<=2;mem_req<=1;state<=FLUSH_WAIT;end
    FLUSH_WAIT:if(mem_done)begin finished<=1;state<=IDLE;end
    V_A:begin
     mem_addr<=cfg[1]+idx;mem_op<=0;mem_req<=1;vcount<=elements-idx<16?elements-idx:16;state<=V_AWAIT;
    end
    V_AWAIT:if(mem_done)begin va<=mem_result;phase<=1;state<=cfg[0]==2?V_B:V_INIT;end
    V_B:begin mem_addr<=cfg[2]+idx;mem_op<=0;mem_req<=1;state<=V_BWAIT;end
    V_BWAIT:if(mem_done)begin vb<=mem_result;state<=V_INIT;end
    V_INIT:begin issued<=0;collected<=0;state<=V_RUN;end
    V_RUN:begin
     if(issued<vcount)begin
      qvalid<=1;issued<=issued+1'b1;
      if(phase==0)begin qvalue<=acc[issued];qmult<=mult[issued];qshift<=shifts[issued];end
      else begin
       qvalue<=phase==1?$signed(va[8*issued+:8]):$signed(vb[8*issued+:8]);
       qmult<=phase==1?cfg[23]:cfg[25];qshift<=phase==1?cfg[24][5:0]:cfg[26][5:0];
      end
     end
     if(qdone)begin
      collected<=collected+1'b1;
      if(phase==1&&cfg[0]==2)first[collected]<=qresult;
      else if(phase==2)vo[8*collected+:8]<=clamp($signed({{32{first[collected][31]}},first[collected]})+$signed({{32{qresult[31]}},qresult}));
      else vo[8*collected+:8]<=clamp({{32{qresult[31]}},qresult});
      if(collected+1==vcount)begin
       if(phase==1&&cfg[0]==2)begin phase<=2;state<=V_INIT;end else state<=V_STORE;
      end
     end
    end
    V_STORE:begin
     mem_addr<=phase==0?cfg[3]+output_offset+ob:cfg[3]+idx;
     mem_vector<=vo;mem_mask<=(17'd1<<vcount)-1'b1;mem_op<=3;mem_req<=1;state<=V_WAIT;
    end
    V_WAIT:if(mem_done)begin
     if(phase!=0)begin if(idx+vcount<elements)begin idx<=idx+vcount;state<=V_A;end else state<=FLUSH;end
     else if(x+1<cfg[12])begin x<=x+1'b1;state<=PIX;end
     else if(y+1<cfg[11])begin x<=0;y<=y+1'b1;state<=PIX;end
     else if(ob+LANES<cfg[13])begin
      ob<=ob+LANES;valid_lanes<=cfg[13]-ob-LANES<LANES?cfg[13]-ob-LANES:LANES;lane<=0;wi<=0;state<=W_REQ;
     end else state<=FLUSH;
    end
    FAIL:begin fatal<=1;finished<=1;state<=IDLE;end
    default:begin error_code<=7;state<=FAIL;end
   endcase
   if(busy&&state!=FAIL&&(mem_fault||ticks>=WATCHDOG))begin fatal<=1;error_code<=mem_fault?4:5;state<=FAIL;end
  end
 end
endmodule

