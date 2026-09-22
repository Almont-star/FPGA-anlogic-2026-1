// HDMI-clock overlay.  Metadata is stable for a whole camera frame, then
// sampled at vertical sync so a box never moves halfway through a display frame.
module xt_osd_overlay(
    input  wire        I_clk,
    input  wire        I_rst_n,
    input  wire        I_video_vsync,
    input  wire        I_video_hsync,
    input  wire        I_video_de,
    input  wire [23:0] I_video_data,
    input  wire [1:0]  I_mode,
    input  wire [1:0]  I_preset,
    input  wire        I_armed,
    input  wire        I_detected,
    input  wire        I_motion,
    input  wire        I_alarm,
    input  wire [15:0] I_alarm_count,
    input  wire [11:0] I_min_x,
    input  wire [11:0] I_max_x,
    input  wire [11:0] I_min_y,
    input  wire [11:0] I_max_y,
    output wire        O_video_vsync,
    output wire        O_video_hsync,
    output wire        O_video_de,
    output wire [23:0] O_video_data
);
    // One-pixel input pipeline isolates the pre-existing HDMI mixer timing
    // cone from the overlay mux.  RGB and timing travel together.
    reg S_video_vsync, S_video_hsync, S_video_de;
    reg [23:0] S_video_data;
    reg S_vsync_d, S_de_d;
    reg [11:0] S_x, S_y;
    reg [1:0] S_mode_1d, S_mode_2d, S_mode;
    reg [1:0] S_preset_1d, S_preset_2d, S_preset;
    reg S_armed_1d, S_armed_2d, S_armed;
    reg S_detected_1d, S_detected_2d, S_detected;
    reg S_motion_1d, S_motion_2d, S_motion;
    reg S_alarm_1d, S_alarm_2d, S_alarm;
    reg [15:0] S_count_1d, S_count_2d, S_count;
    reg [11:0] S_min_x_1d, S_min_x_2d, S_min_x;
    reg [11:0] S_max_x_1d, S_max_x_2d, S_max_x;
    reg [11:0] S_min_y_1d, S_min_y_2d, S_min_y;
    reg [11:0] S_max_y_1d, S_max_y_2d, S_max_y;
    reg [7:0] S_char;
    reg [2:0] S_glyph_row;
    wire [7:0] S_glyph_bits;
    localparam [11:0] ROI_X0 = 12'd320, ROI_X1 = 12'd959, ROI_Y0 = 12'd180, ROI_Y1 = 12'd539;
    wire S_roi = ((S_x >= ROI_X0) && (S_x <= ROI_X1) &&
                  ((S_y == ROI_Y0) || (S_y == ROI_Y1))) ||
                 ((S_y >= ROI_Y0) && (S_y <= ROI_Y1) &&
                  ((S_x == ROI_X0) || (S_x == ROI_X1)));
    wire S_box = S_detected && (((S_x >= S_min_x) && (S_x <= S_max_x) &&
                 ((S_y == S_min_y) || (S_y == S_max_y))) ||
                 ((S_y >= S_min_y) && (S_y <= S_max_y) &&
                 ((S_x == S_min_x) || (S_x == S_max_x))));
    wire S_status_area = (S_x >= 12'd16) && (S_x < 12'd160) &&
                         (S_y >= 12'd180) && (S_y < 12'd188);
    wire S_status_on = S_status_area && S_glyph_bits[7 - S_x[2:0]];

    function [7:0] F_glyph;
        input [7:0] I_char;
        input [2:0] I_row;
        begin
            case(I_char)
                "0": case(I_row) 0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h6e;3:F_glyph=8'h76;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
                "1": case(I_row) 0:F_glyph=8'h18;1:F_glyph=8'h38;2:F_glyph=8'h18;3:F_glyph=8'h18;4:F_glyph=8'h18;5:F_glyph=8'h18;6:F_glyph=8'h7e;default:F_glyph=0;endcase
                "2": case(I_row) 0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h1c;4:F_glyph=8'h30;5:F_glyph=8'h60;6:F_glyph=8'h7e;default:F_glyph=0;endcase
                "3": case(I_row) 0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h1c;4:F_glyph=8'h06;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
                "4": case(I_row) 0:F_glyph=8'h0c;1:F_glyph=8'h1c;2:F_glyph=8'h3c;3:F_glyph=8'h6c;4:F_glyph=8'h7e;5:F_glyph=8'h0c;6:F_glyph=8'h0c;default:F_glyph=0;endcase
                "5": case(I_row) 0:F_glyph=8'h7e;1:F_glyph=8'h60;2:F_glyph=8'h7c;3:F_glyph=8'h06;4:F_glyph=8'h06;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
                "6": case(I_row) 0:F_glyph=8'h1c;1:F_glyph=8'h30;2:F_glyph=8'h60;3:F_glyph=8'h7c;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
                "7": case(I_row) 0:F_glyph=8'h7e;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h0c;4:F_glyph=8'h18;5:F_glyph=8'h18;6:F_glyph=8'h18;default:F_glyph=0;endcase
                "8": case(I_row) 0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h3c;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
                "9": case(I_row) 0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h3e;4:F_glyph=8'h06;5:F_glyph=8'h0c;6:F_glyph=8'h38;default:F_glyph=0;endcase
                "A": case(I_row) 0:F_glyph=8'h18;1:F_glyph=8'h3c;2:F_glyph=8'h66;3:F_glyph=8'h66;4:F_glyph=8'h7e;5:F_glyph=8'h66;6:F_glyph=8'h66;default:F_glyph=0;endcase
                "C": case(I_row) 0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h60;3:F_glyph=8'h60;4:F_glyph=8'h60;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
                "D": case(I_row) 0:F_glyph=8'h78;1:F_glyph=8'h6c;2:F_glyph=8'h66;3:F_glyph=8'h66;4:F_glyph=8'h66;5:F_glyph=8'h6c;6:F_glyph=8'h78;default:F_glyph=0;endcase
                "L": case(I_row) 0:F_glyph=8'h60;1:F_glyph=8'h60;2:F_glyph=8'h60;3:F_glyph=8'h60;4:F_glyph=8'h60;5:F_glyph=8'h60;6:F_glyph=8'h7e;default:F_glyph=0;endcase
                "M": case(I_row) 0:F_glyph=8'h63;1:F_glyph=8'h77;2:F_glyph=8'h7f;3:F_glyph=8'h6b;4:F_glyph=8'h63;5:F_glyph=8'h63;6:F_glyph=8'h63;default:F_glyph=0;endcase
                "P": case(I_row) 0:F_glyph=8'h7c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h7c;4:F_glyph=8'h60;5:F_glyph=8'h60;6:F_glyph=8'h60;default:F_glyph=0;endcase
                "V": case(I_row) 0:F_glyph=8'h66;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h66;4:F_glyph=8'h66;5:F_glyph=8'h3c;6:F_glyph=8'h18;default:F_glyph=0;endcase
                default: F_glyph = 8'h00;
            endcase
        end
    endfunction

    always @(*) begin
        S_char = 8'h20;
        S_glyph_row = S_y[2:0];
        if(S_status_area) begin
            case(S_x[6:3])
                4'd2: S_char = "M";
                4'd3: S_char = "0" + S_mode;
                4'd4: S_char = "P";
                4'd5: S_char = "0" + S_preset;
                4'd6: S_char = "A";
                4'd7: S_char = S_armed ? "1" : "0";
                4'd8: S_char = "D";
                4'd9: S_char = S_detected ? "1" : "0";
                4'd10: S_char = "V";
                4'd11: S_char = S_motion ? "1" : "0";
                4'd12: S_char = "L";
                4'd13: S_char = S_alarm ? "1" : "0";
                4'd14: S_char = "C";
                4'd15: S_char = "0" + (S_count / 100);
                4'd16: S_char = "0" + ((S_count / 10) % 10);
                4'd17: S_char = "0" + (S_count % 10);
                default: S_char = 8'h20;
            endcase
        end
    end
    assign S_glyph_bits = F_glyph(S_char, S_glyph_row);

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_video_vsync <= 1'b0; S_video_hsync <= 1'b0; S_video_de <= 1'b0; S_video_data <= 24'd0;
            S_vsync_d <= 1'b0; S_de_d <= 1'b0; S_x <= 12'd0; S_y <= 12'd0;
            S_mode <= 0; S_preset <= 0; S_armed <= 0; S_detected <= 0; S_motion <= 0; S_alarm <= 0;
            S_count <= 0; S_min_x <= 0; S_max_x <= 0; S_min_y <= 0; S_max_y <= 0;
        end else begin
            S_video_vsync <= I_video_vsync; S_video_hsync <= I_video_hsync;
            S_video_de <= I_video_de; S_video_data <= I_video_data;
            S_vsync_d <= S_video_vsync; S_de_d <= S_video_de;
            S_mode_1d <= I_mode; S_mode_2d <= S_mode_1d;
            S_preset_1d <= I_preset; S_preset_2d <= S_preset_1d;
            S_armed_1d <= I_armed; S_armed_2d <= S_armed_1d;
            S_detected_1d <= I_detected; S_detected_2d <= S_detected_1d;
            S_motion_1d <= I_motion; S_motion_2d <= S_motion_1d;
            S_alarm_1d <= I_alarm; S_alarm_2d <= S_alarm_1d;
            S_count_1d <= I_alarm_count; S_count_2d <= S_count_1d;
            S_min_x_1d <= I_min_x; S_min_x_2d <= S_min_x_1d; S_max_x_1d <= I_max_x; S_max_x_2d <= S_max_x_1d;
            S_min_y_1d <= I_min_y; S_min_y_2d <= S_min_y_1d; S_max_y_1d <= I_max_y; S_max_y_2d <= S_max_y_1d;
            if(S_video_vsync && !S_vsync_d) begin
                S_x <= 0; S_y <= 0;
                S_mode <= S_mode_2d; S_preset <= S_preset_2d; S_armed <= S_armed_2d;
                S_detected <= S_detected_2d; S_motion <= S_motion_2d; S_alarm <= S_alarm_2d;
                S_count <= S_count_2d; S_min_x <= S_min_x_2d; S_max_x <= S_max_x_2d;
                S_min_y <= S_min_y_2d; S_max_y <= S_max_y_2d;
            end else if(S_video_de && !S_de_d) begin
                S_x <= 12'd1;
                S_y <= S_y + 1'b1;
            end else if(S_video_de)
                S_x <= S_x + 1'b1;
        end
    end

    assign O_video_vsync = S_video_vsync;
    assign O_video_hsync = S_video_hsync;
    assign O_video_de = S_video_de;
    assign O_video_data = !S_video_de ? 24'd0 : S_status_on ? 24'hffffff :
                          S_box ? (S_alarm ? 24'hff2020 : 24'h20ff20) :
                          S_roi ? 24'hffff00 : S_video_data;
endmodule
