// Diagnostic sources use the incoming stream's timing. No added registers on
// data or metadata; selection changes only on the input frame marker.
module xt_sc520_probe_source(
    input wire I_clk,I_rst_n,
    input wire [39:0] I_tdata,
    input wire I_tvalid,I_tuser,I_tlast,
    input wire [9:0] I_tdest,
    input wire [2:0] I_select,
    output wire [39:0] O_tdata,
    output wire O_tvalid,O_tuser,O_tlast,
    output wire [9:0] O_tdest,
    output wire [2:0] O_select
);
    reg [2:0] selected;
    reg [8:0] group_x;
    reg [9:0] line_y;
    function [2:0] clean_select;
        input [2:0] requested;
        begin
            case(requested)
                0,1,2,3,4,5,6,7:clean_select=requested;
                default:clean_select=0;
            endcase
        end
    endfunction
    wire [8:0] gx=I_tuser ? 9'd0:group_x;
    wire [9:0] py=I_tuser ? 10'd0:line_y;
    assign O_select=I_tuser ? clean_select(I_select):selected;
    wire synthetic=(O_select==1 || O_select==4);
    // BGGR: unpacker output P0 is in bits 9:0, P3 in bits 39:30. Neutral top/bottom
    // planes include weak RAW values near the measured live signal level.
    function [9:0] bayer_pixel;
        input [10:0] x;
        input [9:0] y;
        reg [9:0] r,g,b,gray;
        begin
            gray=10'd68+{6'd0,x[10:7]};
            r=gray;g=gray;b=gray;
            if(y>=128 && y<384) begin
                if(x<320)begin r=104;g=82;b=74;end
                else if(x<640)begin r=78;g=102;b=78;end
                else if(x<960)begin r=76;g=82;b=104;end
                else begin r=94;g=94;b=94;end
            end else if(y>=384) begin
                gray=10'd80+{6'd0,x[10:7]}+{8'd0,y[7:6]};
                r=gray;g=gray;b=gray;
            end
            if(!y[0] && !x[0])bayer_pixel=b;
            else if(y[0] && x[0])bayer_pixel=r;
            else bayer_pixel=g;
        end
    endfunction
    genvar lane;
    generate for(lane=0;lane<4;lane=lane+1)begin:raw_lane
        wire [10:0] px={gx,2'b00}+lane;
        assign O_tdata[lane*10+:10]=synthetic && I_tvalid
            ? bayer_pixel(px,py):I_tdata[lane*10+:10];
    end endgenerate
    assign O_tvalid=I_tvalid;
    assign O_tuser=I_tuser;
    assign O_tlast=I_tlast;
    assign O_tdest=I_tdest;
    always @(posedge I_clk)begin
        if(!I_rst_n)begin selected<=0;group_x<=0;line_y<=0;end
        else begin
            if(I_tuser)begin selected<=clean_select(I_select);group_x<=0;line_y<=0;end
            if(I_tvalid)begin
                group_x<=I_tlast ? 9'd0:gx+1'b1;
                line_y<=I_tlast ? py+1'b1:py;
            end
        end
    end
endmodule

// Insert after RGB tone. Mode 3 isolates DDR/display from RAW/ISP processing.
// RGB is four packed 24-bit R:G:B pixels, with identical stream qualifiers.
module xt_sc520_probe_rgb(
    input wire I_clk,I_rst_n,
    input wire [95:0] I_tdata,
    input wire I_tvalid,I_tuser,I_tlast,
    input wire [2:0] I_select,
    output wire [95:0] O_tdata,
    output wire O_tvalid,O_tuser,O_tlast,
    output wire [2:0] O_select
);
    reg [2:0] selected;
    reg [8:0] group_x;
    reg [9:0] line_y;
    function [2:0] clean_select;
        input [2:0] requested;
        begin
            case(requested)
                0,1,2,3,4,5,6,7:clean_select=requested;
                default:clean_select=0;
            endcase
        end
    endfunction
    wire [8:0] gx=I_tuser ? 9'd0:group_x;
    wire [9:0] py=I_tuser ? 10'd0:line_y;
    assign O_select=I_tuser ? clean_select(I_select):selected;
    function [23:0] rgb_pixel;
        input [10:0] x;
        input [9:0] y;
        reg [7:0] gray;
        begin
            gray=8'd8+{1'b0,x[10:7],3'b000};
            rgb_pixel={gray,gray,gray};
            if(y>=128 && y<384) begin
                if(x<320)rgb_pixel=24'h684036;
                else if(x<640)rgb_pixel=24'h36683a;
                else if(x<960)rgb_pixel=24'h384068;
                else rgb_pixel=24'h787878;
            end else if(y>=384) begin
                gray=8'd40+{1'b0,x[10:7],3'b000}+{4'd0,y[7:6],2'b00};
                rgb_pixel={gray,gray,gray};
            end
        end
    endfunction
    genvar lane;
    generate for(lane=0;lane<4;lane=lane+1)begin:rgb_lane
        wire [10:0] px={gx,2'b00}+lane;
        assign O_tdata[lane*24+:24]=(O_select==3 && I_tvalid)
            ? rgb_pixel(px,py):I_tdata[lane*24+:24];
    end endgenerate
    assign O_tvalid=I_tvalid;
    assign O_tuser=I_tuser;
    assign O_tlast=I_tlast;
    always @(posedge I_clk)begin
        if(!I_rst_n)begin selected<=0;group_x<=0;line_y<=0;end
        else begin
            if(I_tuser)begin selected<=clean_select(I_select);group_x<=0;line_y<=0;end
            if(I_tvalid)begin
                group_x<=I_tlast ? 9'd0:gx+1'b1;
                line_y<=I_tlast ? py+1'b1:py;
            end
        end
    end
endmodule
