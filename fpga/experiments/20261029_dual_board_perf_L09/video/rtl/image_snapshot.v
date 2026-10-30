// Frozen RGB888 snapshot. Both reset inputs must be asserted together.
module image_snapshot #(
    parameter integer SRC_WIDTH=1280, SRC_HEIGHT=720,
    parameter integer STEP=8,
    parameter integer WIDTH=SRC_WIDTH/STEP, HEIGHT=SRC_HEIGHT/STEP
)(
    input wire I_cap_clk, I_cap_rst_n,
    input wire [95:0] I_rgb,
    input wire I_valid, I_sof, I_eol,
    input wire I_clk, I_rst_n, I_release,
    output reg O_frame_ready,
    output reg [31:0] O_frame_id,
    input wire [15:0] I_read_addr,
    output wire [7:0] O_read_data
);
    localparam integer PIXELS=WIDTH*HEIGHT;
    localparam integer PIXEL_ADDR_BITS=$clog2(PIXELS);
    localparam integer WORDS=SRC_WIDTH/4;
    localparam integer X_STEP=STEP/4;
    reg [23:0] pixels [0:PIXELS-1];
    reg [23:0] read_pixel;
    reg [1:0] read_channel;
    reg read_valid;
    reg [15:0] x_word, y_line, write_index;
    reg capturing, busy, done_toggle;
    reg [31:0] source_frame_id, frozen_frame_id;
    reg release_toggle;
    (* ASYNC_REG="TRUE" *) reg release_meta, release_sync;
    (* ASYNC_REG="TRUE" *) reg done_meta, done_sync;
    reg release_seen, done_seen;
    wire start=I_sof && (!busy || capturing);
    wire active=start || (capturing && !I_sof);
    wire [15:0] current_x=I_sof ? 16'd0 : x_word;
    wire [15:0] current_y=I_sof ? 16'd0 : y_line;
    wire [15:0] current_index=start ? 16'd0 : write_index;
    wire line_ok=(I_eol == (current_x==WORDS-1));
    wire selected=(current_x % X_STEP == 0) && (current_y % STEP == 0);
    wire ram_write_en=I_cap_rst_n && active && I_valid && line_ok &&
        current_y<SRC_HEIGHT && selected && current_index<PIXELS;
    wire [PIXEL_ADDR_BITS-1:0] ram_write_addr=current_index[PIXEL_ADDR_BITS-1:0];
    wire [PIXEL_ADDR_BITS-1:0] ram_read_addr=I_read_addr/16'd3;

    // Keep a plain dual-clock RAM template: no reset or output-range mux on
    // either memory port. Range qualification belongs after the RAM register.
    always @(posedge I_cap_clk) begin
        if(ram_write_en) pixels[ram_write_addr]<=I_rgb[23:0];
    end
    always @(posedge I_clk) begin
        read_pixel<=pixels[ram_read_addr];
    end
    always @(posedge I_clk) begin
        read_valid<=I_read_addr < PIXELS*3;
        read_channel<=I_read_addr%16'd3;
    end
    assign O_read_data=!read_valid ? 8'd0 : read_channel==0 ? read_pixel[23:16] :
                       read_channel==1 ? read_pixel[15:8] : read_pixel[7:0];

    always @(posedge I_cap_clk) begin
        if(!I_cap_rst_n) begin
            release_meta<=0; release_sync<=0;
        end else begin
            release_meta<=release_toggle;
            release_sync<=release_meta;
        end
    end
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            done_meta<=0; done_sync<=0; done_seen<=0;
            release_toggle<=0; O_frame_ready<=0; O_frame_id<=0;
        end else begin
            done_meta<=done_toggle;
            done_sync<=done_meta;
            if(done_sync!=done_seen) begin
                // frozen_frame_id and RAM have been stable for two read clocks.
                done_seen<=done_sync;
                O_frame_id<=frozen_frame_id;
                O_frame_ready<=1;
            end else if(I_release && O_frame_ready) begin
                O_frame_ready<=0;
                release_toggle<=~release_toggle;
            end
        end
    end

    always @(posedge I_cap_clk) begin
        if(!I_cap_rst_n) begin
            x_word<=0; y_line<=0; write_index<=0;
            capturing<=0; busy<=0; done_toggle<=0; release_seen<=0;
            source_frame_id<=0; frozen_frame_id<=0;
        end else begin
            if(release_sync!=release_seen) begin
                release_seen<=release_sync;
                busy<=0;
            end
            if(I_sof) begin
                source_frame_id<=source_frame_id+1'b1;
                x_word<=0; y_line<=0; write_index<=0;
                capturing<=start;
                if(start) begin
                    busy<=1;
                    frozen_frame_id<=source_frame_id+1'b1;
                end
            end
            if(active && I_valid) begin
                if(!line_ok || current_y>=SRC_HEIGHT) begin
                    // A malformed frame is discarded without publishing RAM.
                    capturing<=0;
                    busy<=0;
                end else begin
                    if(selected) begin
                        write_index<=current_index+1'b1;
                    end
                    if(I_eol) begin
                        x_word<=0;
                        if(current_y==SRC_HEIGHT-1) begin
                            capturing<=0;
                            if(current_index==PIXELS) done_toggle<=~done_toggle;
                            else busy<=0;
                        end else y_line<=current_y+1'b1;
                    end else begin
                        x_word<=current_x+1'b1;
                        y_line<=current_y;
                    end
                end
            end
        end
    end
endmodule
