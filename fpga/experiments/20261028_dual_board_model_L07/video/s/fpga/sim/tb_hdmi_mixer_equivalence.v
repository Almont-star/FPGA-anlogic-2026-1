`timescale 1ns/1ps
// Frozen b247fcf mixer versus the real optimized mixer, including all debug modes.
module tb_hdmi_mixer_equivalence;
    reg clk = 0;
    always #5 clk = ~clk;
    reg rst_n = 0;
    reg vsync = 0, hsync = 0, de = 0, user = 0, last = 0;
    reg [23:0] rgb = 0;
    reg [3:0] debug_status = 0;
    integer clocks = 0, active_pixels = 0;
    genvar m;
    generate for (m=0; m<4; m=m+1) begin: modes
        wire rd_new, rd_old, vs_new, vs_old, hs_new, hs_old, de_new, de_old;
        wire [23:0] rgb_new, rgb_old;
        hdmi_mixer #(.DEBUG_MODE(m)) dut (
            .I_clk(clk), .I_rst_n(rst_n), .I_video_vsync(vsync),
            .I_video_hsync(hsync), .I_video_de(de), .I_video_user(user),
            .I_video_last(last), .I_debug_status(debug_status),
            .O_video_rd_en(rd_new), .I_video_rd_data(rgb),
            .O_hdmi_vsync(vs_new), .O_hdmi_hsync(hs_new),
            .O_hdmi_de(de_new), .O_hdmi_data(rgb_new));
        hdmi_mixer_reference #(.DEBUG_MODE(m)) reference_dut (
            .I_clk(clk), .I_rst_n(rst_n), .I_video_vsync(vsync),
            .I_video_hsync(hsync), .I_video_de(de), .I_video_user(user),
            .I_video_last(last), .I_debug_status(debug_status),
            .O_video_rd_en(rd_old), .I_video_rd_data(rgb),
            .O_hdmi_vsync(vs_old), .O_hdmi_hsync(hs_old),
            .O_hdmi_de(de_old), .O_hdmi_data(rgb_old));
        always @(posedge clk) begin
            #1;
            if ({rd_new,vs_new,hs_new,de_new,rgb_new} !==
                {rd_old,vs_old,hs_old,de_old,rgb_old})
                $fatal(1,"mixer mismatch debug=%0d cycle=%0d xy=%0d,%0d new=%h old=%h",
                       m,clocks,dut.S_x_2d,dut.S_y_2d,rgb_new,rgb_old);
            if (rst_n && de_new && (^rgb_new === 1'bx))
                $fatal(1,"unknown active pixel debug=%0d",m);
        end
    end endgenerate
    always @(posedge clk) begin
        clocks = clocks + 1;
        if (rst_n && de) active_pixels = active_pixels + 1;
    end
    integer frame, x, y, i, d;
    task blank(input integer cycles);
        integer n;
        begin
            for (n=0;n<cycles;n=n+1) begin
                @(negedge clk); de=0; user=0; last=0; hsync=(n<4);
                rgb=24'h112233; debug_status=n;
            end
        end
    endtask
    initial begin
        repeat(4) @(negedge clk);
        rst_n=1;
        // Exhaust all 5-bit lookup inputs, including non-rendered 24..31.
        for(i=0;i<32;i=i+1)
            if(modes[0].dut.F_scale_24_to_16(i) !== 4'((i*16)/24))
                $fatal(1,"scale lookup mismatch i=%0d",i);
        for(frame=0;frame<2;frame=frame+1) begin
            blank(12);
            // Seed both counters identically; the two frames render all ten digits.
            @(negedge clk);
            if(frame==0) begin
                {modes[0].dut.S_cnt_d5,modes[0].dut.S_cnt_d4,modes[0].dut.S_cnt_d3,
                 modes[0].dut.S_cnt_d2,modes[0].dut.S_cnt_d1,modes[0].dut.S_cnt_d0}=24'h012344;
                {modes[0].reference_dut.S_cnt_d5,modes[0].reference_dut.S_cnt_d4,modes[0].reference_dut.S_cnt_d3,
                 modes[0].reference_dut.S_cnt_d2,modes[0].reference_dut.S_cnt_d1,modes[0].reference_dut.S_cnt_d0}=24'h012344;
            end else begin
                {modes[0].dut.S_cnt_d5,modes[0].dut.S_cnt_d4,modes[0].dut.S_cnt_d3,
                 modes[0].dut.S_cnt_d2,modes[0].dut.S_cnt_d1,modes[0].dut.S_cnt_d0}=24'h678908;
                {modes[0].reference_dut.S_cnt_d5,modes[0].reference_dut.S_cnt_d4,modes[0].reference_dut.S_cnt_d3,
                 modes[0].reference_dut.S_cnt_d2,modes[0].reference_dut.S_cnt_d1,modes[0].reference_dut.S_cnt_d0}=24'h678908;
            end
            user=1; vsync=1;
            blank(8); vsync=0;
            for(y=0;y<720;y=y+1) begin
                for(x=0;x<1280;x=x+1) begin
                    @(negedge clk); de=1; user=0; last=(x==1279); hsync=0;
                    rgb={8'(x^y),8'(x+y+frame),8'(x*3-y)};
                    debug_status=(x+y)&15;
                end
                blank(48);
            end
        end
        blank(16);
        // Decimal carry and independent 32-bit counter wrap retain old behavior.
        @(negedge clk);
        modes[0].dut.S_frame_cnt=32'hffffffff;
        modes[0].reference_dut.S_frame_cnt=32'hffffffff;
        {modes[0].dut.S_cnt_d5,modes[0].dut.S_cnt_d4,modes[0].dut.S_cnt_d3,
         modes[0].dut.S_cnt_d2,modes[0].dut.S_cnt_d1,modes[0].dut.S_cnt_d0}=24'h999999;
        {modes[0].reference_dut.S_cnt_d5,modes[0].reference_dut.S_cnt_d4,modes[0].reference_dut.S_cnt_d3,
         modes[0].reference_dut.S_cnt_d2,modes[0].reference_dut.S_cnt_d1,modes[0].reference_dut.S_cnt_d0}=24'h999999;
        user=1;
        @(negedge clk); user=0;
        if(modes[0].dut.S_frame_cnt !== 0 ||
           {modes[0].dut.S_cnt_d5,modes[0].dut.S_cnt_d4,modes[0].dut.S_cnt_d3,
            modes[0].dut.S_cnt_d2,modes[0].dut.S_cnt_d1,modes[0].dut.S_cnt_d0} !== 0)
            $fatal(1,"counter wrap changed");
        blank(8);
        if(active_pixels != 1843200) $fatal(1,"frame coverage incomplete");
        $display("tb_hdmi_mixer_equivalence PASS cycles=%0d active_pixels=%0d debug_modes=4 lookup_inputs=32",
                 clocks,active_pixels);
        $finish;
    end
endmodule
