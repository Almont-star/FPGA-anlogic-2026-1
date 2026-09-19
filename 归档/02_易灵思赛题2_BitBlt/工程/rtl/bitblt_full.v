`timescale 1ns/1ps

// RGB565 2D rendering core. Addresses are byte addresses. The narrow memory
// port is the functional reference; the AXI burst transport is separate.
module bitblt_full (
    input wire clk, input wire resetn, input wire vblank,
    input wire [15:0] apb_paddr, input wire apb_psel, input wire apb_penable,
    input wire apb_pwrite, input wire [31:0] apb_pwdata, output reg [31:0] apb_prdata,
    output wire apb_pready, output wire apb_pslverror,
    output reg mem_valid, output reg mem_write, output reg [31:0] mem_addr,
    output reg [15:0] mem_wdata, input wire [15:0] mem_rdata, input wire mem_ready,
    output reg [31:0] display_base, output wire busy, output wire done, output wire error
);
    localparam REG_CTRL=16'h0000, REG_STATUS=16'h0004, REG_SRC=16'h0008,
               REG_DST=16'h000c, REG_SRC_STRIDE=16'h0010, REG_DST_STRIDE=16'h0014,
               REG_SIZE=16'h0018, REG_COLOR=16'h001c, REG_CYCLES=16'h0020,
               REG_DISPLAY_NEXT=16'h0024, REG_ALPHA=16'h0028, REG_COLOR_KEY=16'h002c;
    localparam OP_FILL=3'd0, OP_COPY=3'd1, OP_ALPHA=3'd2, OP_KEY=3'd3;
    localparam ST_IDLE=4'd0, ST_FILL=4'd1, ST_COPY_RD=4'd2, ST_COPY_WR=4'd3,
               ST_ALPHA_SRC=4'd4, ST_ALPHA_DST=4'd5, ST_ALPHA_WR=4'd6,
               ST_KEY_RD=4'd7, ST_KEY_WR=4'd8;
    reg [31:0] src_reg,dst_reg,src_stride_reg,dst_stride_reg,display_next;
    reg [15:0] width_reg,height_reg,color_reg,key_reg;
    reg [7:0] alpha_reg;
    reg [2:0] op_reg;
    reg swap_pending;
    reg [31:0] src_work,dst_work,src_stride_work,dst_stride_work;
    reg [15:0] width_work,height_work,color_work,key_work,row_work,col_work,fg_pixel,bg_pixel;
    reg [7:0] alpha_work;
    reg [2:0] op_work;
    reg backward_work;
    reg [31:0] cycles_reg;
    reg busy_reg,done_reg,error_reg;
    reg [3:0] state;
    wire apb_write=apb_psel && apb_penable && apb_pwrite;
    wire [31:0] src_pixel_addr=src_work+row_work*src_stride_work+{15'd0,col_work,1'b0};
    wire [31:0] dst_pixel_addr=dst_work+row_work*dst_stride_work+{15'd0,col_work,1'b0};
    wire [12:0] blend_r=(fg_pixel[15:11]*alpha_work)+(bg_pixel[15:11]*(8'd255-alpha_work));
    wire [13:0] blend_g=(fg_pixel[10:5]*alpha_work)+(bg_pixel[10:5]*(8'd255-alpha_work));
    wire [12:0] blend_b=(fg_pixel[4:0]*alpha_work)+(bg_pixel[4:0]*(8'd255-alpha_work));
    wire [15:0] blended_pixel={blend_r[12:8],blend_g[13:8],blend_b[12:8]};
    assign apb_pready=1'b1; assign apb_pslverror=1'b0;
    assign busy=busy_reg; assign done=done_reg; assign error=error_reg;

    task select_start_state;
      begin case(op_work)
        OP_FILL: state<=ST_FILL; OP_COPY: state<=ST_COPY_RD;
        OP_ALPHA: state<=ST_ALPHA_SRC; OP_KEY: state<=ST_KEY_RD;
        default: state<=ST_IDLE; endcase end
    endtask
    task advance_pixel;
      begin
       if(backward_work) begin
        if(col_work==0) begin
         if(row_work==0) begin busy_reg<=0; done_reg<=1; state<=ST_IDLE; end
         else begin row_work<=row_work-1'b1; col_work<=width_work-1'b1; select_start_state; end
        end else begin col_work<=col_work-1'b1; select_start_state; end
       end else begin
        if(col_work==width_work-1'b1) begin
         if(row_work==height_work-1'b1) begin busy_reg<=0; done_reg<=1; state<=ST_IDLE; end
         else begin row_work<=row_work+1'b1; col_work<=0; select_start_state; end
        end else begin col_work<=col_work+1'b1; select_start_state; end
       end
      end
    endtask

    always @(*) begin
      case(apb_paddr)
       REG_CTRL: apb_prdata={28'd0,op_reg,1'b0}; REG_STATUS: apb_prdata={29'd0,error_reg,done_reg,busy_reg};
       REG_SRC: apb_prdata=src_reg; REG_DST: apb_prdata=dst_reg;
       REG_SRC_STRIDE: apb_prdata=src_stride_reg; REG_DST_STRIDE: apb_prdata=dst_stride_reg;
       REG_SIZE: apb_prdata={height_reg,width_reg}; REG_COLOR: apb_prdata={16'd0,color_reg};
       REG_CYCLES: apb_prdata=cycles_reg; REG_DISPLAY_NEXT: apb_prdata=display_next;
       REG_ALPHA: apb_prdata={24'd0,alpha_reg}; REG_COLOR_KEY: apb_prdata={16'd0,key_reg};
       default: apb_prdata=0; endcase
    end

    always @(posedge clk or negedge resetn) begin
      if(!resetn) begin
       src_reg<=0;dst_reg<=0;src_stride_reg<=0;dst_stride_reg<=0;width_reg<=0;height_reg<=0;color_reg<=0;key_reg<=16'hf81f;alpha_reg<=8'hff;op_reg<=0;display_base<=0;display_next<=0;swap_pending<=0;
       src_work<=0;dst_work<=0;src_stride_work<=0;dst_stride_work<=0;width_work<=0;height_work<=0;color_work<=0;key_work<=0;alpha_work<=0;op_work<=0;row_work<=0;col_work<=0;backward_work<=0;fg_pixel<=0;bg_pixel<=0;cycles_reg<=0;busy_reg<=0;done_reg<=0;error_reg<=0;state<=ST_IDLE;mem_valid<=0;mem_write<=0;mem_addr<=0;mem_wdata<=0;
      end else begin
       if(vblank && swap_pending) begin display_base<=display_next;swap_pending<=0;end
       if(busy_reg) cycles_reg<=cycles_reg+1'b1;
       if(apb_write) case(apb_paddr)
        REG_SRC:src_reg<=apb_pwdata; REG_DST:dst_reg<=apb_pwdata; REG_SRC_STRIDE:src_stride_reg<=apb_pwdata; REG_DST_STRIDE:dst_stride_reg<=apb_pwdata;
        REG_SIZE:begin width_reg<=apb_pwdata[15:0];height_reg<=apb_pwdata[31:16];end
        REG_COLOR:color_reg<=apb_pwdata[15:0]; REG_ALPHA:alpha_reg<=apb_pwdata[7:0]; REG_COLOR_KEY:key_reg<=apb_pwdata[15:0];
        REG_DISPLAY_NEXT:begin display_next<=apb_pwdata;swap_pending<=1;end
        REG_STATUS:begin if(apb_pwdata[1])done_reg<=0;if(apb_pwdata[2])error_reg<=0;end
        REG_CTRL:begin op_reg<=apb_pwdata[3:1]; if(apb_pwdata[0]&&!busy_reg) begin
          if(width_reg==0||height_reg==0||apb_pwdata[3:1]>OP_KEY) error_reg<=1;
          else begin
           src_work<=src_reg;dst_work<=dst_reg;src_stride_work<=src_stride_reg;dst_stride_work<=dst_stride_reg;width_work<=width_reg;height_work<=height_reg;color_work<=color_reg;key_work<=key_reg;alpha_work<=alpha_reg;op_work<=apb_pwdata[3:1];
           backward_work<=(dst_reg>src_reg)&&(dst_reg<src_reg+height_reg*src_stride_reg);
           if((dst_reg>src_reg)&&(dst_reg<src_reg+height_reg*src_stride_reg))begin row_work<=height_reg-1'b1;col_work<=width_reg-1'b1;end else begin row_work<=0;col_work<=0;end
           busy_reg<=1;done_reg<=0;error_reg<=0;cycles_reg<=0;
           case(apb_pwdata[3:1]) OP_FILL:state<=ST_FILL;OP_COPY:state<=ST_COPY_RD;OP_ALPHA:state<=ST_ALPHA_SRC;OP_KEY:state<=ST_KEY_RD;endcase
          end
        end end
       endcase
       case(state)
        ST_IDLE:mem_valid<=0;
        ST_FILL:begin if(!mem_valid)begin mem_valid<=1;mem_write<=1;mem_addr<=dst_pixel_addr;mem_wdata<=color_work;end else if(mem_ready)begin mem_valid<=0;advance_pixel;end end
        ST_COPY_RD:begin if(!mem_valid)begin mem_valid<=1;mem_write<=0;mem_addr<=src_pixel_addr;end else if(mem_ready)begin fg_pixel<=mem_rdata;mem_valid<=0;state<=ST_COPY_WR;end end
        ST_COPY_WR:begin if(!mem_valid)begin mem_valid<=1;mem_write<=1;mem_addr<=dst_pixel_addr;mem_wdata<=fg_pixel;end else if(mem_ready)begin mem_valid<=0;advance_pixel;end end
        ST_ALPHA_SRC:begin if(!mem_valid)begin mem_valid<=1;mem_write<=0;mem_addr<=src_pixel_addr;end else if(mem_ready)begin fg_pixel<=mem_rdata;mem_valid<=0;state<=ST_ALPHA_DST;end end
        ST_ALPHA_DST:begin if(!mem_valid)begin mem_valid<=1;mem_write<=0;mem_addr<=dst_pixel_addr;end else if(mem_ready)begin bg_pixel<=mem_rdata;mem_valid<=0;state<=ST_ALPHA_WR;end end
        ST_ALPHA_WR:begin if(!mem_valid)begin mem_valid<=1;mem_write<=1;mem_addr<=dst_pixel_addr;mem_wdata<=blended_pixel;end else if(mem_ready)begin mem_valid<=0;advance_pixel;end end
        ST_KEY_RD:begin if(!mem_valid)begin mem_valid<=1;mem_write<=0;mem_addr<=src_pixel_addr;end else if(mem_ready)begin fg_pixel<=mem_rdata;mem_valid<=0;if(mem_rdata==key_work)advance_pixel;else state<=ST_KEY_WR;end end
        ST_KEY_WR:begin if(!mem_valid)begin mem_valid<=1;mem_write<=1;mem_addr<=dst_pixel_addr;mem_wdata<=fg_pixel;end else if(mem_ready)begin mem_valid<=0;advance_pixel;end end
        default:state<=ST_IDLE;
       endcase
      end
    end
endmodule
