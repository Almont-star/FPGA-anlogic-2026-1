`timescale 1ns/1ps
`ifndef CASE_MODE
`define CASE_MODE 0
`endif
module tb_actual_isp_tone;
 localparam MODE=`CASE_MODE, W=1280, H=720, GROUPS=W/4, FRAMES=4;
 reg clk=0,rst=0,valid=0,user=0,last=0;
 reg [39:0] raw=0;
 reg [9:0] dest=0;
 wire [127:0] actual_data,golden_data;
 wire actual_valid,actual_user,actual_last,actual_ready;
 wire golden_valid,golden_user,golden_last,golden_ready;
 reg [39:0] mapped0=0,mapped1=0;
 reg [4:0] meta0=0,meta1=0;
 reg [9:0] dest0=0,dest1=0;
 integer f,y,x,lane,code,tick=0,raw_checks=0,converter_checks=0;
 integer packed_count=0,awb_count=0,line_count=0,run_count=0,user_count=0;
 integer mapping_checks=0,zero_frame_checks=0,pack_phase=0,warmup_unknown=0;
 reg previous_awb_valid=0;
 reg [95:0] previous_awb_data=0;
 reg [127:0] expected_packed=0;
 reg expected_pack_valid=0;
 reg [31:0] expected8=0;
 reg expected8_valid=0;
 always #5 clk=~clk;

 function integer tone(input integer v);
  integer z;
  begin
   z=v>64?v-64:0;
   if(MODE==0)tone=v;
   else if(MODE==1)tone=z;
   else if(MODE==3)tone=z>255?1023:z*4;
   else if(z<=4)tone=z*4;
   else if(z<=32)tone=16+12*(z-4);
   else if(z<=64)tone=352+5*(z-32);
   else if(z<=128)tone=512+3*(z-64);
   else if(z<=256)tone=704+z-128;
   else if(z<=512)tone=832+(z-256)/2;
   else if(z<959)tone=960+(z-512)/8+(z-512)/64;
   else tone=1023;
  end
 endfunction
 function [39:0] map_raw(input [39:0] data,input bit v);
  integer n;
  begin
   map_raw=0;
   if(v)for(n=0;n<4;n=n+1)map_raw[n*10+:10]=10'(tone(data[n*10+:10]));
  end
 endfunction
 // The oracle does not call the production mapping function. It performs
 // integer arithmetic above and independently pipelines ALL metadata.
 always @(posedge clk)begin
  if(!rst)begin mapped0<=0;mapped1<=0;meta0<=0;meta1<=0;dest0<=0;dest1<=0;end
  else begin
   mapped0<=map_raw(raw,valid);mapped1<=mapped0;
   meta0<={2'b00,user,last,valid};meta1<=meta0;
   dest0<=dest;dest1<=dest0;
  end
 end
 isp_top actual(.axi4s_video_aclk(clk),.I_rst_n(rst),.I_tlast(last),
  .I_tuser(user),.I_tdata(raw),.I_tvalid(valid),.I_tdest(dest),.O_tready(1'b1),
  .O_tdata(actual_data),.O_tlast(actual_last),.O_tuser(actual_user),
  .O_tvalid(actual_valid),.I_tready(actual_ready));
 isp_top_reference golden(.axi4s_video_aclk(clk),.I_rst_n(rst),.I_tlast(meta1[1]),
  .I_tuser(meta1[2]),.I_tdata(mapped1),.I_tvalid(meta1[0]),.I_tdest(dest1),.O_tready(1'b1),
  .O_tdata(golden_data),.O_tlast(golden_last),.O_tuser(golden_user),
  .O_tvalid(golden_valid),.I_tready(golden_ready));

 // Sample RAW8 input before the edge; the converter consumes the old core
 // outputs. The expression is intentionally reversed relative to RAW lane
 // numbering, matching the real converter's published byte order.
 always @(posedge clk)begin
  tick=tick+1;
  expected8={actual.S_black_tdata[9:2],actual.S_black_tdata[19:12],
             actual.S_black_tdata[29:22],actual.S_black_tdata[39:32]};
  expected8_valid=actual.S_black_tvalid;
  expected_pack_valid=0;
  expected_packed=0;
  if(rst && actual.awb_O_tvalid)begin
   case(pack_phase)
    1:begin expected_pack_valid=1;expected_packed={previous_awb_data,actual.awb_O_tdata[95:64]};end
    2:begin expected_pack_valid=1;expected_packed={previous_awb_data[63:0],actual.awb_O_tdata[95:32]};end
    3:begin expected_pack_valid=1;expected_packed={previous_awb_data[31:0],actual.awb_O_tdata};end
   endcase
   pack_phase=(pack_phase+1)%4;
   previous_awb_data=actual.awb_O_tdata;
  end else pack_phase=0;
  #1;
  if(rst)begin
   if({actual.S_black_tvalid,actual.S_black_tuser,actual.S_black_tlast,actual.S_black_tdest}
      !=={meta1[0],meta1[2],meta1[1],dest1})$fatal(1,"metadata mismatch MODE%0d tick%0d",MODE,tick);
   if(actual.S_black_tdata!==mapped1)$fatal(1,"RAW4 lanes mismatch MODE%0d tick%0d",MODE,tick);
   if(meta1[0])raw_checks=raw_checks+4;
   if(actual.u_demosaic.raw_matrix_3x3_buffer_d.mipi_to_raw_converter_r0.O_raw_tvalid!==expected8_valid)
    $fatal(1,"actual converter valid shift mismatch");
   if(expected8_valid)begin
    if(actual.u_demosaic.raw_matrix_3x3_buffer_d.mipi_to_raw_converter_r0.O_raw_tdata!==expected8)
     $fatal(1,"actual converter lane/high8 mismatch");
    converter_checks=converter_checks+4;
   end
   if({actual_valid,actual_user,actual_last,actual_ready}!=={golden_valid,golden_user,golden_last,golden_ready})
    $fatal(1,"ISP control divergence MODE%0d tick%0d",MODE,tick);
   if(actual_data!==golden_data)$fatal(1,"ISP bytes divergence MODE%0d tick%0d",MODE,tick);
   if(actual_valid!==expected_pack_valid || (expected_pack_valid && actual_data!==expected_packed))
    $fatal(1,"DDR packing mismatch MODE%0d tick%0d",MODE,tick);
   if(actual_valid)begin
    if(^actual_data===1'bx)begin
     if(packed_count>=W*H*3/16)$fatal(1,"unknown actual ISP/DDR pixel after warmup");
     warmup_unknown=warmup_unknown+1;
    end
    packed_count=packed_count+1;
   end
   if(actual_user)user_count=user_count+1;
   if(actual.awb_O_tvalid)begin
    awb_count=awb_count+1;run_count=run_count+1;
    // First MEASURED frame is a uniform 64 RAW10 input. Modes1/2 produce zero,
    // exercising zero RGB sums (+1 accumulator seed) and divider/AWB output.
    if(awb_count>GROUPS*H && awb_count<=2*GROUPS*H && MODE!=0)begin
     if(actual.awb_O_tdata!==0)$fatal(1,"BLC all-black frame acquired nonzero RGB");
     zero_frame_checks=zero_frame_checks+4;
    end
    if(actual.u_awb.sum_r[0]===0 || actual.u_awb.sum_g[0]===0 || actual.u_awb.sum_b[0]===0)
     $fatal(1,"unexpected zero denominator seed");
   end
   if(previous_awb_valid&&!actual.awb_O_tvalid)begin
    if(run_count!=GROUPS || run_count%4!=0)$fatal(1,"AWB line continuity count%0d",run_count);
    run_count=0;line_count=line_count+1;
   end
   previous_awb_valid=actual.awb_O_tvalid;
  end
 end
 task idle(input integer count);
  integer q;
  begin for(q=0;q<count;q=q+1)begin @(negedge clk);valid=0;user=0;last=0;raw=40'hfffffffff;dest=10'h2ab;end end
 endtask
 initial begin
  idle(12);rst=1;idle(6);
  for(f=0;f<FRAMES;f=f+1)begin
   // SOF is deliberately not coincident with valid; the metadata still moves.
   @(negedge clk);user=1;valid=0;dest=10'h155;
   idle(4);
   for(y=0;y<H;y=y+1)begin
    for(x=0;x<GROUPS;x=x+1)begin
     @(negedge clk);valid=1;last=(x==GROUPS-1);user=0;dest=10'(y);
     for(lane=0;lane<4;lane=lane+1)begin
      if(f<=1)code=64;
      else if(f==2)code=((y%2)==0?(lane%2==0?64:128):(lane%2==0?128:64));
      else code=(y*17+x*4+lane)%1024;
      raw[lane*10+:10]=10'(code);
     end
     // RAW unpacking may have holes; zhenghe restores continuous ISP lines.
     if(x%4==3)idle(1);
    end
    idle(72);
   end
   idle(400);
  end
  idle(600);
  if(raw_checks!=FRAMES*W*H || converter_checks!=raw_checks)$fatal(1,"RAW counts incomplete %0d/%0d",raw_checks,converter_checks);
  if(awb_count!=FRAMES*GROUPS*H || line_count!=FRAMES*H)$fatal(1,"ISP line/pixel count mismatch %0d/%0d",awb_count,line_count);
  if(packed_count!=FRAMES*W*H*3/16 || user_count!=FRAMES)$fatal(1,"DDR/SOF counts mismatch %0d/%0d",packed_count,user_count);
  $display("tb_actual_isp_tone PASS MODE%0d measured_frames3 warmup_frames1 native%0dx%0d RAWpixels%0d high8pixels%0d RGBpixels%0d DDRbytes%0d lines%0d SOF%0d blackpixels%0d warmup_Xbeats%0d",MODE,W,H,raw_checks,converter_checks,awb_count*4,packed_count*16,line_count,user_count,zero_frame_checks,warmup_unknown);
  $finish;
 end
 initial begin #20000000;$fatal(1,"timeout");end
endmodule
