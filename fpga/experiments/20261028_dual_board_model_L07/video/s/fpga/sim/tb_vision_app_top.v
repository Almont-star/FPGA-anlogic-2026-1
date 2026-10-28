`timescale 1ns/1ps
module tb_vision_app_top;
 reg ic=0,hc=0,ir=0,hr=0;
 reg[3:0]key=4'hf;
 reg[95:0]id=0;
 reg il=0,iu=0,iv=0,vs=0,hs=0,de=0;
 reg[23:0]hd=0;
 reg saw_stream=0;
 wire[95:0]od;
 wire ol,ou,ov,ovs,ohs,ode,buzz;
 wire[23:0]ohd;
 wire[3:0]led;
 integer row,col;
 always #5 ic=~ic;
 always #7 hc=~hc;
 always @(posedge ic)if(ov)saw_stream<=1;
 vision_app_top #(.IMG_WIDTH(8),.IMG_HEIGHT(4),.MIN_RED_PIXELS(4),.MIN_BOX_SIZE(2),
  .ROI_X0(2),.ROI_X1(5),.ROI_Y0(1),.ROI_Y1(2),.MIN_ROI_RED_PIXELS(2),
  .KEY_DEBOUNCE_CYCLES(2),.KEY_COUNT_WIDTH(2)) dut(
  .I_isp_clk(ic),.I_isp_rst_n(ir),.I_key_n(key),.I_sw1(1'b1),.I_sw4(1'b1),
  .I_isp_tdata(id),.I_isp_tlast(il),.I_isp_tuser(iu),.I_isp_tvalid(iv),
  .O_isp_tdata(od),.O_isp_tlast(ol),.O_isp_tuser(ou),.O_isp_tvalid(ov),
  .I_hdmi_clk(hc),.I_hdmi_rst_n(hr),.I_hdmi_vsync(vs),.I_hdmi_hsync(hs),
  .I_hdmi_de(de),.I_hdmi_data(hd),.O_hdmi_vsync(ovs),.O_hdmi_hsync(ohs),
  .O_hdmi_de(ode),.O_hdmi_data(ohd),.O_led(led),.O_buzzer_n(buzz));
 task press_key;
  input integer bit_no;
  begin
   @(negedge ic);key[bit_no]=0;
   repeat(8)@(negedge ic);
   key[bit_no]=1;
   repeat(8)@(negedge ic);
  end
 endtask
 task frame;
  input red;
  begin
   for(row=0;row<4;row=row+1)for(col=0;col<2;col=col+1)begin
    @(negedge ic);iv=1;iu=(row==0&&col==0);il=(col==1);
    id={4{red?24'hff0000:24'h000000}};
   end
   @(negedge ic);iv=0;iu=0;il=0;
   repeat(12)@(negedge ic);
  end
 endtask
 initial begin
  repeat(2)@(posedge ic);@(negedge ic);ir=1;hr=1;
  press_key(2);press_key(3);
  if(dut.S_armed||dut.S_preset!=2'd1||dut.S_count!=0||led[0]||!buzz)
   $fatal(1,"KEY3-KEY4 must have no system action");
  press_key(0);
  frame(1);
  if(dut.S_mode!=2'd1||!saw_stream||led[3]||dut.S_count!=0)
   $fatal(1,"K1 mode or unarmed video integration failed");
  if(!dut.S_meta_valid||dut.S_meta[71]||dut.S_meta[67:66]!=2'd1)
   $fatal(1,"HDMI metadata missed K1 mode or fixed disarmed state");
  press_key(1);frame(1);
  if(dut.S_mode!=0||dut.S_style!=1||dut.S_meta[76:74]!=1||dut.S_armed)
   $fatal(1,"K2 style missed actual pipeline / HDMI metadata");
  $display("tb_vision_app_top PASS");$finish;
 end
endmodule
