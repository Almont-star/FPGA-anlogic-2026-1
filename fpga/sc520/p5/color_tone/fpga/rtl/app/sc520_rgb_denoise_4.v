// Joint RGB range filter before AWB/tone. A rejected neighbor contributes
// the current pixel, so the denominator stays eight and DC is exact.
// Input on edge k appears on edge k+3, including standalone frame markers.
module sc520_rgb_denoise_4 #(
    parameter integer WIDTH=1280, HEIGHT=720, RANGE=16
)(
    input wire I_clk,I_rst_n,I_bypass,
    input wire [95:0] I_tdata,
    input wire I_valid,I_user,I_last,
    output reg [95:0] O_tdata,
    output reg O_valid,O_user,O_last
);
    localparam integer WORDS=WIDTH/4;
    localparam integer ADDRESS_BITS=$clog2(WORDS);
    reg [10:0] word_x,row_y;
    wire [10:0] x_now=I_user ? 11'd0:word_x;
    wire [10:0] y_now=I_user ? 11'd0:row_y;
    reg bypass_frame;
    wire bypass_now=I_user ? I_bypass:bypass_frame;

    reg [95:0] current_a;
    wire [95:0] above_a,older_a;
    reg [47:0] west_current,west_above,west_older;
    reg [10:0] x_a,y_a;
    reg [2:0] meta_a,meta_b,meta_c;
    reg bypass_a,bypass_b,bypass_c;
    reg [3:0] inside_b,inside_c;
    reg [95:0] original_b,original_c,average_c;

    function [7:0] distance;
        input [7:0] a,b;
        begin distance=a>=b ? a-b:b-a;end
    endfunction
    function [23:0] choose_neighbor;
        input [23:0] neighbor,anchor;
        begin
            if(distance(neighbor[23:16],anchor[23:16])<=RANGE &&
               distance(neighbor[15:8],anchor[15:8])<=RANGE &&
               distance(neighbor[7:0],anchor[7:0])<=RANGE)
                choose_neighbor=neighbor;
            else choose_neighbor=anchor;
        end
    endfunction
    function [23:0] sample_left;
        input [95:0] row;
        input [47:0] west;
        input integer lane,offset;
        begin
            if(lane>=offset) sample_left=row[(lane-offset)*24+:24];
            else sample_left=west[(lane-offset+2)*24+:24];
        end
    endfunction

    // PH1P port B explicitly supplies read-before-write for the first row.
    // The second row writes its old first-row value one clock later; its
    // read and write addresses differ for the supported WIDTH>=8 stream.
    // Neither memory resets; the first two rows bypass stale contents.
    sc520_rgb_history_ram #(.ADDRESS_BITS(ADDRESS_BITS),.SAME_PORT(1)) row1(
        .clk(I_clk),.we(I_rst_n && I_valid),.re(I_rst_n && I_valid),
        .wa(x_now[ADDRESS_BITS-1:0]),.ra(x_now[ADDRESS_BITS-1:0]),
        .data(I_tdata),.q(above_a));
    sc520_rgb_history_ram #(.ADDRESS_BITS(ADDRESS_BITS),.SAME_PORT(0)) row2(
        .clk(I_clk),.we(I_rst_n && meta_a[0]),.re(I_rst_n && I_valid),
        .wa(x_a[ADDRESS_BITS-1:0]),.ra(x_now[ADDRESS_BITS-1:0]),
        .data(above_a),.q(older_a));
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            word_x<=0;row_y<=0;bypass_frame<=0;
            current_a<=0;
            west_current<=0;west_above<=0;west_older<=0;
            x_a<=0;y_a<=0;meta_a<=0;bypass_a<=0;
            meta_b<=0;meta_c<=0;bypass_b<=0;bypass_c<=0;
            inside_b<=0;inside_c<=0;original_b<=0;original_c<=0;
            O_valid<=0;O_user<=0;O_last<=0;
        end else begin
            if(I_user) begin word_x<=0;row_y<=0;bypass_frame<=I_bypass;end
            if(I_valid) begin
                word_x<=I_last ? 11'd0:x_now+1'b1;
                row_y<=I_last ? y_now+1'b1:y_now;
                current_a<=I_tdata;
            end
            meta_a<={I_user,I_last,I_valid};
            x_a<=x_now;y_a<=y_now;bypass_a<=bypass_now;
            if(meta_a[0]) begin
                west_current<=current_a[95:48];
                west_above<=above_a[95:48];west_older<=older_a[95:48];
            end
            meta_b<=meta_a;bypass_b<=bypass_a;original_b<=current_a;
            inside_b<={4{y_a>=2}} & (x_a==0 ? 4'b1100:4'b1111);
            meta_c<=meta_b;bypass_c<=bypass_b;inside_c<=inside_b;original_c<=original_b;
            {O_user,O_last,O_valid}<=meta_c;
        end
    end

    genvar p,c;
    generate for(p=0;p<4;p=p+1) begin: pixel
        wire [23:0] anchor=current_a[p*24+:24];
        wire [23:0] n0=choose_neighbor(sample_left(older_a,west_older,p,2),anchor);
        wire [23:0] n1=choose_neighbor(sample_left(older_a,west_older,p,1),anchor);
        wire [23:0] n2=choose_neighbor(sample_left(older_a,west_older,p,0),anchor);
        wire [23:0] n3=choose_neighbor(sample_left(above_a,west_above,p,2),anchor);
        wire [23:0] n4=choose_neighbor(sample_left(above_a,west_above,p,1),anchor);
        wire [23:0] n5=choose_neighbor(sample_left(above_a,west_above,p,0),anchor);
        wire [23:0] n6=choose_neighbor(sample_left(current_a,west_current,p,2),anchor);
        wire [23:0] n7=choose_neighbor(sample_left(current_a,west_current,p,1),anchor);
        for(c=0;c<3;c=c+1) begin: channel
            reg [9:0] top_b,middle_b;
            reg [8:0] left_b;
            wire [11:0] total={2'b0,top_b}+{2'b0,middle_b}+{3'b0,left_b}+12'd4;
            always @(posedge I_clk) begin
                if(!I_rst_n) begin
                    top_b<=0;middle_b<=0;left_b<=0;
                    average_c[p*24+c*8+:8]<=0;
                    O_tdata[p*24+c*8+:8]<=0;
                end else begin
                    top_b<={2'b0,n0[c*8+:8]}+{2'b0,n1[c*8+:8]}+{2'b0,n2[c*8+:8]};
                    middle_b<={2'b0,n3[c*8+:8]}+{2'b0,n4[c*8+:8]}+{2'b0,n5[c*8+:8]};
                    left_b<={1'b0,n6[c*8+:8]}+{1'b0,n7[c*8+:8]};
                    average_c[p*24+c*8+:8]<=total[10:3];
                    if(!meta_c[0]) O_tdata[p*24+c*8+:8]<=0;
                    else if(bypass_c || !inside_c[p]) O_tdata[p*24+c*8+:8]<=original_c[p*24+c*8+:8];
                    else O_tdata[p*24+c*8+:8]<=average_c[p*24+c*8+:8];
                end
            end
        end
    end endgenerate
endmodule

// Equal-width clocked PH1P memory, using the same primitive configuration
// as the project's existing generated video RAM wrappers.
module sc520_rgb_history_ram #(parameter ADDRESS_BITS=9,SAME_PORT=0)(
    input wire clk,we,re,
    input wire [ADDRESS_BITS-1:0] wa,ra,
    input wire [95:0] data,
    output wire [95:0] q
);
    PH1P_LOGIC_ERAM #(
        .DATA_WIDTH_A(96),.DATA_WIDTH_B(96),
        .ADDR_WIDTH_A(ADDRESS_BITS),.ADDR_WIDTH_B(ADDRESS_BITS),
        .DATA_DEPTH_A(1<<ADDRESS_BITS),.DATA_DEPTH_B(1<<ADDRESS_BITS),
        .MODE("DP"),.REGMODE_A("NOREG"),.REGMODE_B("NOREG"),
        .WRITEMODE_A("NORMAL"),.WRITEMODE_B("READBEFOREWRITE"),
        .IMPLEMENT("20K(FAST)"),.ECC_ENCODE("DISABLE"),.ECC_DECODE("DISABLE"),
        .CLKMODE("ASYNC"),.SSROVERCE("DISABLE"),
        .OREGSET_A("RESET"),.OREGSET_B("RESET"),
        .RESETMODE_A("ASYNC"),.RESETMODE_B("ASYNC"),
        .ASYNC_RESET_RELEASE_A("ASYNC"),.ASYNC_RESET_RELEASE_B("ASYNC"),
        .INIT_FILE("NONE"),.FILL_ALL("NONE")
    ) mem(
        .clka(clk),.clkb(clk),.dia(data),.dib(SAME_PORT ? data:96'd0),
        .addra(wa),.addrb(ra),.cea(1'b1),.ceb(re),
        .wea(SAME_PORT ? 1'b0:we),.web(SAME_PORT ? we:1'b0),
        .ocea(1'b0),.oceb(1'b0),.rsta(1'b0),.rstb(1'b0),
        .bea(1'b0),.beb(1'b0),.ecc_sbiterrinj(1'b0),.ecc_dbiterrinj(1'b0),
        .doa(),.dob(q),.ecc_sbiterr(),.ecc_dbiterr());
endmodule
