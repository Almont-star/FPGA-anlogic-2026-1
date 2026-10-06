`timescale 1ns/1ps
module tb_awb_zero_channels;
 reg clk=0,rst=0,user=0,valid=0;
 reg [95:0] data=0;
 wire [95:0] out;
 wire ov;
 integer scene,y,x,t=0,pixels=0,zero_denominators=0,clamps=0,zero_scene=0;
 reg [95:0] exp[0:49999];
 integer put=0,get=0;
 always #5 clk=~clk;
 awb #(.IMG_WIDTH(1280),.IMG_HEIGHT(4)) dut(.I_clk(clk),.I_rst_n(rst),
  .I_tlast(1'b0),.I_tuser(user),.I_tdata(data),.I_tvalid(valid),
  .O_tdata(out),.O_tvalid(ov),.O_tready(1'b1));
 always @(posedge clk)begin
  t=t+1;
  if(rst && valid)begin exp[put]=data;put=put+1;end
  if(rst && dut.I_tvalid_r1)begin
   if(dut.sum_r[0]===0 || dut.sum_b[0]===0)zero_denominators=zero_denominators+1;
  end
  #1;
  if(rst)begin
   if(dut.in_r_r1==20'hfffff || dut.in_b_r1==20'hfffff)clamps=clamps+1;
   if(ov)begin
    if(get>=put || ^out===1'bx)$fatal(1,"unknown/spurious AWB output");
    // G is not gain-multiplied; absent R/B channels cannot be invented.
    for(integer lane=0;lane<4;lane=lane+1)begin
     if(out[lane*24+8+:8]!==exp[get][lane*24+8+:8])$fatal(1,"green changed");
     if(exp[get][lane*24+16+:8]==0 && out[lane*24+16+:8]!==0)$fatal(1,"zero R changed");
     if(exp[get][lane*24+:8]==0 && out[lane*24+:8]!==0)$fatal(1,"zero B changed");
    end
    if(exp[get]==0)begin if(out!==0)$fatal(1,"black changed");zero_scene=zero_scene+4;end
    get=get+1;pixels=pixels+4;
   end
  end
 end
 task idle(input integer n);
  for(integer i=0;i<n;i=i+1)begin @(negedge clk);valid=0;user=0;data=0;end
 endtask
 initial begin
  idle(10);rst=1;idle(60);
  for(scene=0;scene<3;scene=scene+1)begin
   @(negedge clk);user=1;valid=0;
   idle(4);
   for(y=0;y<4;y=y+1)begin
    for(x=0;x<320;x=x+1)begin
     @(negedge clk);valid=1;user=0;
     case(scene)
      0:data=0;
      1:data={4{24'h004000}};
      2:data={4{24'h400020}};
     endcase
    end
    idle(80);
   end
   idle(200);
  end
  idle(200);
  if(put!=3840 || get!=put || zero_scene!=5120 || clamps==0 || zero_denominators!=0)
   $fatal(1,"coverage incomplete put%0d get%0d blackpixels%0d clamps%0d div0%0d",put,get,zero_scene,clamps,zero_denominators);
  $display("tb_awb_zero_channels PASS pixels%0d allblackpixels%0d clamp_cycles%0d denominator_zero_requests%0d accumulator_seed1_avoids_div0",pixels,zero_scene,clamps,zero_denominators);
  $finish;
 end
 initial begin #1000000;$fatal(1,"timeout");end
endmodule
