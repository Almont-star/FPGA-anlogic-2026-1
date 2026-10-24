`timescale 1ns/1ps
module tb_ext_sensor_i2c;
 reg clk=0,rst=0,req=0,ack_enable=1;
 reg[15:0] exposure=16'h0456,gain=16;
 always #5 clk=~clk;
 tri1 sda;wire scl,cam_done,ae_done,cfg_error;
 uicfgcs500_720p #(.CLK_DIV(16)) dut(
 .I_clk(clk),.I_rst_n(rst),.I_ae_req(req),.I_ae(exposure),.I_ag(gain),
 .O_cam_scl(scl),.IO_cam_sda(sda),.O_cfg_done(cam_done),.O_ae_cfg_done(ae_done),.O_cfg_error(cfg_error));
 // Respond only in ACK slots; bytes below are reconstructed from the wires.
 assign sda=(ack_enable&&dut.u_i2c.IIC_S==3)?1'b0:1'bz;
 reg[31:0] packet=0;integer bits=0,transactions=0;reg checking=0;
 reg[23:0] expected[0:4];
 always @(posedge scl)begin
  if(dut.u_i2c.IIC_S==2)begin
   packet={packet[30:0],sda};bits=bits+1;
   if(bits==32)begin
    if(checking)begin
     if(transactions>=5)$fatal(1,"too many AE writes");
     if(packet!=={8'h6c,expected[transactions]})$fatal(1,"I2C wire mismatch %h expected %h",packet,{8'h6c,expected[transactions]});
     transactions=transactions+1;
    end
    bits=0;
   end
  end
 end
 task update;begin
  @(negedge clk);req=1;@(negedge clk);req=0;
  wait(!ae_done);wait(ae_done);repeat(10)@(negedge clk);
 end endtask
 initial begin
  expected[0]=24'h3e0000;expected[1]=24'h3e0145;expected[2]=24'h3e0260;
  expected[3]=24'h3e0803;expected[4]=24'h3e0920;
  repeat(4)@(negedge clk);rst=1;wait(cam_done);repeat(10)@(negedge clk);
  if(cfg_error)$fatal(1,"ACK initialization failed");
  checking=1;transactions=0;bits=0;update();
  if(transactions!=5||cfg_error)$fatal(1,"AE register transaction count/error %d",transactions);
  // At gain index 80 the retained sensor table must produce 0F20.
  gain=80;expected[3]=24'h3e080f;transactions=0;repeat(10)@(negedge clk);update();
  if(transactions!=5||cfg_error)$fatal(1,"gain table update");
  checking=0;ack_enable=0;update();
  if(!cfg_error)$fatal(1,"NACK was not latched until transaction completion");
  repeat(100)@(negedge clk);if(!cfg_error)$fatal(1,"NACK flag not sticky");
  ack_enable=1;checking=1;transactions=0;bits=0;update();
  if(cfg_error||transactions!=5)$fatal(1,"next update did not clear error/recover");
  $display("tb_ext_sensor_i2c PASS");$finish;
 end
 initial begin #15000000;$fatal(1,"sensor timeout");end
endmodule
