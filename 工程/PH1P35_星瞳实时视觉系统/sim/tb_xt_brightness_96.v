`timescale 1ns / 1ps
//=============================================================================
// 文件名  : tb_xt_brightness_96.v
// 作用    : xt_brightness_96 的自检测试（仿真用，不参与综合）。
//
// 怎么用（安路 TD 自带仿真 / ModelSim / Icarus Verilog 都可以）：
//   把 rtl\app\xt_brightness_96.v 和本文件一起加入仿真，
//   跑 1us，看下面打印的结果：每一个 [PASS] 就代表那一项算术是对的。
//
// 覆盖的检查项：
//   1) 中性灰 128 → 192（1.5 倍）
//   2) 纯白 255 → 255（限幅，不能回绕成 126！）
//   3) 纯红（255,0,0）→（255,0,0）
//   4) 暗蓝（0,0,64）→（0,0,96）
//   5) 系数 1.0 倍时必须是"原值不变"（恒等）
//   6) 边界：254 与 255 的处理
//   7) 96bit 里 4 个像素各自独立处理，顺序不能错
//=============================================================================
module tb_xt_brightness_96;

    // ---- 被测模块：系数 1.5 倍 ----
    reg  [95:0] S_data_15;
    wire [95:0] S_out_15;
    xt_brightness_96 #(.GAIN_1E8(16'd384)) u_dut_15 (
        .I_tdata(S_data_15),
        .O_tdata(S_out_15)
    );

    // ---- 第二个实例：系数 1.0 倍，用来验证"恒等" ----
    reg  [95:0] S_data_10;
    wire [95:0] S_out_10;
    xt_brightness_96 #(.GAIN_1E8(16'd256)) u_dut_10 (
        .I_tdata(S_data_10),
        .O_tdata(S_out_10)
    );

    integer S_fail;

    // 期望值换算：out = min(255, (in * 384) >> 8)
    function [7:0] F_expect15;
        input [7:0] I_in;
        reg [31:0]  S_mul;
        begin
            S_mul = I_in * 384;
            F_expect15 = (S_mul > 65280) ? 8'd255 : S_mul[15:8];
        end
    endfunction

    // 造一个 4 像素的 96bit 字：像素0 在最低 24 位
    function [95:0] F_word;
        input [23:0] I_p0, I_p1, I_p2, I_p3;
        begin
            F_word = {I_p3, I_p2, I_p1, I_p0};
        end
    endfunction

    // 比较一个像素 24bit：R=[23:16], G=[15:8], B=[7:0]
    task F_check_pixel;
        input [8*32-1:0] I_name;
        input [23:0]     I_got;
        input [7:0]      I_er, I_eg, I_eb;
        begin
            if((I_got[23:16] === I_er) && (I_got[15:8] === I_eg) && (I_got[7:0] === I_eb)) begin
                $display("[PASS] %0s : got R=%0d G=%0d B=%0d", I_name, I_got[23:16], I_got[15:8], I_got[7:0]);
            end else begin
                S_fail = S_fail + 1;
                $display("[FAIL] %0s : got R=%0d G=%0d B=%0d , expect R=%0d G=%0d B=%0d",
                         I_name, I_got[23:16], I_got[15:8], I_got[7:0], I_er, I_eg, I_eb);
            end
        end
    endtask

    initial begin
        S_fail     = 0;
        S_data_15  = 96'd0;
        S_data_10  = 96'd0;

        $display("==== xt_brightness_96 自检开始（系数 1.5 倍）====");

        // 组合逻辑，给上数据等 1ns 就能看结果
        #10;

        // ---- 1) 中性灰 128 → 192 ----
        S_data_15 = F_word(24'h808080, 24'h808080, 24'h808080, 24'h808080);
        #10;
        F_check_pixel("中性灰 128  (1.5x)", S_out_15[23:0], F_expect15(8'd128), F_expect15(8'd128), F_expect15(8'd128));
        if(F_expect15(8'd128) !== 8'd192) begin
            S_fail = S_fail + 1;
            $display("[FAIL] 期望值公式本身不对：128*1.5 应为 192");
        end

        // ---- 2) 纯白 255 → 255（限幅）----
        S_data_15 = F_word(24'hFFFFFF, 24'hFFFFFF, 24'hFFFFFF, 24'hFFFFFF);
        #10;
        F_check_pixel("纯白 255   (限幅)", S_out_15[23:0], 8'd255, 8'd255, 8'd255);

        // ---- 3) 纯红 (255,0,0) ----
        S_data_15 = F_word(24'hFF0000, 24'hFF0000, 24'hFF0000, 24'hFF0000);
        #10;
        F_check_pixel("纯红 255,0,0", S_out_15[23:0], 8'd255, 8'd0, 8'd0);

        // ---- 4) 暗蓝 (0,0,64) → (0,0,96) ----
        S_data_15 = F_word(24'h000040, 24'h000040, 24'h000040, 24'h000040);
        #10;
        F_check_pixel("暗蓝 0,0,64 (1.5x)", S_out_15[23:0], 8'd0, 8'd0, 8'd96);

        // ---- 5) 边界：254 与 255 ----
        S_data_15 = F_word(24'hFEFEFE, 24'hFEFEFE, 24'hFEFEFE, 24'hFEFEFE);
        #10;
        F_check_pixel("边界 254,254,254", S_out_15[23:0], F_expect15(8'd254), F_expect15(8'd254), F_expect15(8'd254));

        // ---- 6) 4 个像素独立且顺序正确：0=黑 1=灰64 2=灰128 3=白 ----
        S_data_15 = F_word(24'h000000, 24'h404040, 24'h808080, 24'hFFFFFF);
        #10;
        F_check_pixel("打包像素0 = 黑 0",    S_out_15[23:0],   F_expect15(8'd0),   F_expect15(8'd0),   F_expect15(8'd0));
        F_check_pixel("打包像素1 = 灰 64",   S_out_15[47:24],  F_expect15(8'd64),  F_expect15(8'd64),  F_expect15(8'd64));
        F_check_pixel("打包像素2 = 灰 128",  S_out_15[71:48],  F_expect15(8'd128), F_expect15(8'd128), F_expect15(8'd128));
        F_check_pixel("打包像素3 = 白 255",  S_out_15[95:72],  F_expect15(8'd255), F_expect15(8'd255), F_expect15(8'd255));

        // ---- 7) 系数 1.0 倍必须是恒等（原值不变）----
        $display("==== 系数 1.0 倍：恒等检查 ====");
        S_data_10 = F_word(24'h123456, 24'h789ABC, 24'hDEF012, 24'h000000);
        #10;
        if(S_out_10 === S_data_10) begin
            $display("[PASS] 1.0 倍恒等：输出与输入完全一致");
        end else begin
            S_fail = S_fail + 1;
            $display("[FAIL] 1.0 倍不恒等！in=%h out=%h", S_data_10, S_out_10);
        end

        // ---- 汇总 ----
        $display("=================================================");
        if(S_fail == 0)
            $display("全部通过：提亮算术正确（0 个失败项）");
        else
            $display("有 %0d 个失败项，请把上面 [FAIL] 的行发给我", S_fail);
        $display("=================================================");
        $finish;
    end

endmodule
