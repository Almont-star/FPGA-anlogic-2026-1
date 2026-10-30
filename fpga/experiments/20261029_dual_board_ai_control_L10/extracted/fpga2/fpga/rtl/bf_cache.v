// Single-master 4KiB write-back cache. Synchronous RAM banks are deliberate:
// async reads/multiple write addresses expanded into 33k FFs in TD experiment r2.
// Check inferred ERAM in each new area report. CPU cache is maintained around accelerator access.
module bf_cache #(parameter INDEX=8,parameter TIMEOUT=5000000)(
 input clk,input resetn,input maint_req,output reg maint_busy,output reg maint_done,input valid,input [25:0] addr,input [31:0] wdata,input [3:0] wstrb,
 output reg ready,output reg [31:0] rdata,output reg fault,
 output reg line_req,output reg line_write,output reg [25:0] line_addr,output reg [127:0] line_wdata,
 input line_done,input [127:0] line_rdata,input line_error
);
 localparam N=1<<INDEX;
 localparam IDLE=0,LOOKUP=1,WB_WAIT=2,READ_WAIT=4,REFRESH=5,FINISH=6,M_READ=7,M_CHECK=8,M_WAIT=9,M_NEXT=10;
 (* ram_style="bram" *) reg [31:0] d0[0:N-1],d1[0:N-1],d2[0:N-1],d3[0:N-1];
 reg [31:0] q0,q1,q2,q3;
 reg [25-INDEX-4:0] tag[0:N-1];reg [N-1:0] live,dirty;
 reg [INDEX-1:0] mi;
 reg [3:0] state;reg [25:0] saved;reg [31:0] wd;reg [3:0] ws;reg [31:0] timer;
 wire [INDEX-1:0] si=saved[INDEX+3:4];
 wire [INDEX-1:0] ri=maint_busy?mi:(state==IDLE?addr[INDEX+3:4]:si);
 wire hit=live[si]&&tag[si]==saved[25:INDEX+4];
 reg [15:0] ram_we;reg [127:0] ram_in;
 always @*begin
  ram_we=0;ram_in={4{wd}};
  if(resetn)begin
   if(state==LOOKUP&&hit)ram_we[4*saved[3:2]+:4]=ws;
   if(state==READ_WAIT&&line_done&&!line_error)begin ram_we=16'hffff;ram_in=line_rdata;end
  end
 end
 // One synchronous read per bank, byte-enabled writes; no reset on RAM.
 always @(posedge clk)begin
  q0<=d0[ri];
  if(ram_we[0])d0[si][7:0]<=ram_in[7:0];if(ram_we[1])d0[si][15:8]<=ram_in[15:8];
  if(ram_we[2])d0[si][23:16]<=ram_in[23:16];if(ram_we[3])d0[si][31:24]<=ram_in[31:24];
 end
 always @(posedge clk)begin
  q1<=d1[ri];
  if(ram_we[4])d1[si][7:0]<=ram_in[39:32];if(ram_we[5])d1[si][15:8]<=ram_in[47:40];
  if(ram_we[6])d1[si][23:16]<=ram_in[55:48];if(ram_we[7])d1[si][31:24]<=ram_in[63:56];
 end
 always @(posedge clk)begin
  q2<=d2[ri];
  if(ram_we[8])d2[si][7:0]<=ram_in[71:64];if(ram_we[9])d2[si][15:8]<=ram_in[79:72];
  if(ram_we[10])d2[si][23:16]<=ram_in[87:80];if(ram_we[11])d2[si][31:24]<=ram_in[95:88];
 end
 always @(posedge clk)begin
  q3<=d3[ri];
  if(ram_we[12])d3[si][7:0]<=ram_in[103:96];if(ram_we[13])d3[si][15:8]<=ram_in[111:104];
  if(ram_we[14])d3[si][23:16]<=ram_in[119:112];if(ram_we[15])d3[si][31:24]<=ram_in[127:120];
 end
 always @(posedge clk)begin
  ready<=0;line_req<=0;maint_done<=0;
  if(!resetn)begin
   maint_busy<=0;maint_done<=0;mi<=0;state<=IDLE;live<=0;dirty<=0;fault<=0;timer<=0;ready<=0;line_req<=0;line_write<=0;
   line_addr<=0;line_wdata<=0;rdata<=0;saved<=0;wd<=0;ws<=0;
  end else if(fault)begin
   // A timed-out transaction may still return. Do not reuse it before reset.
   maint_busy<=0;ready<=valid;rdata<=0;
   if(maint_req)maint_done<=1;
  end else begin
   case(state)
    IDLE:if(maint_req)begin maint_busy<=1;mi<=0;state<=M_READ;end
    else if(valid)begin saved<=addr;wd<=wdata;ws<=wstrb;state<=LOOKUP;end
    LOOKUP:begin
     timer<=0;
     if(hit)begin
      case(saved[3:2])0:rdata<=q0;1:rdata<=q1;2:rdata<=q2;3:rdata<=q3;endcase
      if(|ws)dirty[si]<=1;
      ready<=1;state<=FINISH;
     end else if(live[si]&&dirty[si])begin
      line_req<=1;line_write<=1;line_addr<={tag[si],si,4'b0};line_wdata<={q3,q2,q1,q0};state<=WB_WAIT;
     end else begin line_req<=1;line_write<=0;line_addr<={saved[25:4],4'b0};state<=READ_WAIT;end
    end
    WB_WAIT:if(line_done)begin
     if(line_error)begin fault<=1;ready<=1;rdata<=0;state<=FINISH;end
     else begin dirty[si]<=0;timer<=0;line_req<=1;line_write<=0;line_addr<={saved[25:4],4'b0};state<=READ_WAIT;end
    end
    READ_WAIT:if(line_done)begin
     if(line_error)begin fault<=1;ready<=1;rdata<=0;state<=FINISH;end
     else begin tag[si]<=saved[25:INDEX+4];live[si]<=1;dirty[si]<=0;state<=REFRESH;end
    end
    REFRESH:state<=LOOKUP; // Read just-refilled RAM before serving the CPU.
    FINISH:state<=IDLE;   // Retire handshake; do not issue same store twice.
    M_READ:state<=M_CHECK;
    M_CHECK:begin
     timer<=0;
     if(live[mi]&&dirty[mi])begin
      line_req<=1;line_write<=1;line_addr<={tag[mi],mi,4'b0};line_wdata<={q3,q2,q1,q0};state<=M_WAIT;
     end else state<=M_NEXT;
    end
    M_WAIT:if(line_done)begin
     if(line_error)begin fault<=1;maint_busy<=0;maint_done<=1;state<=IDLE;end
     else state<=M_NEXT;
    end
    M_NEXT:begin
     live[mi]<=0;dirty[mi]<=0;
     if(mi==N-1)begin maint_busy<=0;maint_done<=1;state<=IDLE;end
     else begin mi<=mi+1'b1;state<=M_READ;end
    end
    default:state<=IDLE;
   endcase
   if(state==WB_WAIT||state==READ_WAIT||state==M_WAIT)begin
    timer<=timer+1'b1;
    if(timer==TIMEOUT&&!line_done)begin
     fault<=1;ready<=1;rdata<=0;state<=FINISH;
     if(state==M_WAIT)begin maint_busy<=0;maint_done<=1;end
    end
   end
  end
 end
endmodule
