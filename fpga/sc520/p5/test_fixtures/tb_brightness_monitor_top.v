`timescale 1ns/1ps
module tb_brightness_monitor_top;
    reg clk=0,hclk=0,rst=0,valid=0,user=0,last=0,fs=0,fe=0;
    reg [39:0] raw=0;
    always #5 clk=~clk;
    always #7 hclk=~hclk;
    wire [3:0] led;
    wire buzz;
    design_top_wrapper dut(.I_sys_clk(clk),.I_rst_n(rst),.I_key_n(4'hf),
      .I_sw1(1'b1),.I_sw4(1'b1),.O_led(led),.O_buzzer_n(buzz));
    integer y,x;
    task idle(input integer n);
        begin repeat(n)begin @(negedge clk);valid=0;user=0;last=0;fs=0;fe=0;end end
    endtask
    initial begin
        force dut.S_csi_rx_clk=clk;
        force dut.S_hdmi_pixel_clk=hclk;
        force dut.S_24m_clk=clk;
        force dut.S_pll_lock=rst;
        force dut.S_hdmi_rst_n=rst;
        force dut.S_hs_rx_valid=1'b0;
        force dut.S_hs_rx_data=16'd0;
        force dut.S_lane_error=4'd0;
        force dut.S_csi_frame_start=fs;
        force dut.S_csi_frame_end=fe;
        force dut.S_axis_tdata=raw;
        force dut.S_axis_tvalid=valid;
        force dut.S_axis_tuser=user;
        force dut.S_axis_tlast=last;
        idle(8);rst=1;idle(8);
        @(negedge clk);user=1;fs=1;
        idle(4);
        for(y=0;y<720;y=y+1)begin
            for(x=0;x<320;x=x+1)begin
                @(negedge clk);valid=1;last=(x==319);
                raw=y[0] ? {10'd512,10'd256,10'd512,10'd256}
                         : {10'd128,10'd64,10'd128,10'd64};
            end
            idle(8);
        end
        @(negedge clk);fe=1;
        idle(20);
        @(negedge clk);user=1;fs=1;
        idle(20);
        if(dut.S_sc520_camera_valid!==1'b1)$fatal(1,"full monitor not published to HDMI");
        if(dut.S_sc520_camera_hdmi[97:78]!==20'd230400 || dut.S_sc520_camera_hdmi[77:68]!==10'd720)
            $fatal(1,"wrong geometry %h",dut.S_sc520_camera_hdmi);
        if(dut.S_sc520_camera_hdmi[67:64]!==0 || dut.S_sc520_camera_hdmi[23]!==1'b1)
            $fatal(1,"invalid RAW statistics %h",dut.S_sc520_camera_hdmi);
        if(dut.S_sc520_camera_hdmi[63:24]!=={10'd64,10'd128,10'd256,10'd512})
            $fatal(1,"pre-tone RAW phases wrong %h",dut.S_sc520_camera_hdmi[63:24]);
        $display("tb_brightness_monitor_top PASS native720p rawStats=64,128,256,512 coherentHDMIMailbox");
        $finish;
    end
    initial begin #10000000;$fatal(1,"timeout");end
endmodule
