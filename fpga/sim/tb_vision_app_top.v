`timescale 1ns/1ps
// Integration smoke test; compile with app RTL and edge_detect_96 in TangDynasty.
module tb_vision_app_top;
 reg ic=0,hc=0,ir=0,hr=0;reg[3:0]key=4'hf;reg[95:0]id=0;reg il=0,iu=0,iv=0;reg vs=0,hs=0,de=0;reg[23:0]hd=0;wire[95:0]od;wire ol,ou,ov,ovs,ohs,ode,buzz;wire[23:0]ohd;wire[3:0]led;always#5 ic=~ic;always#7 hc=~hc;
 vision_app_top dut(.I_isp_clk(ic),.I_isp_rst_n(ir),.I_key_n(key),.I_isp_tdata(id),.I_isp_tlast(il),.I_isp_tuser(iu),.I_isp_tvalid(iv),.O_isp_tdata(od),.O_isp_tlast(ol),.O_isp_tuser(ou),.O_isp_tvalid(ov),.I_hdmi_clk(hc),.I_hdmi_rst_n(hr),.I_hdmi_vsync(vs),.I_hdmi_hsync(hs),.I_hdmi_de(de),.I_hdmi_data(hd),.O_hdmi_vsync(ovs),.O_hdmi_hsync(ohs),.O_hdmi_de(ode),.O_hdmi_data(ohd),.O_led(led),.O_buzzer_n(buzz));
 initial begin repeat(2)@(posedge ic);ir=1;hr=1;@(negedge ic);id={4{24'hff0000}};iu=1;iv=1;@(negedge ic);iu=0;il=1;@(negedge ic);iv=0;il=0;@(negedge hc);vs=1;@(negedge hc);vs=0;de=1;hd=24'h123456;repeat(4)@(posedge hc);$display("tb_vision_app_top smoke PASS");$finish;end
endmodule
