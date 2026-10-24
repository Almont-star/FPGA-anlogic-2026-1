// Measurement sideband only: no pixel, FIFO, address or arbitration changes.
// The same free-running microsecond Gray clock is observed in capture and HDMI.
module xt_time_decode(input wire I_clk,I_rst_n,input wire[31:0] I_gray,output reg[31:0] O_us);
 (* ASYNC_REG="TRUE" *) reg[31:0] gray_meta,gray_sync;
 reg[31:0] decoded;integer k;
 always @*begin decoded[31]=gray_sync[31];for(k=30;k>=0;k=k-1)decoded[k]=decoded[k+1]^gray_sync[k];end
 always @(posedge I_clk)begin
  if(!I_rst_n)begin gray_meta<=0;gray_sync<=0;O_us<=0;end
  else begin gray_meta<=I_gray;gray_sync<=gray_meta;O_us<=decoded;end
 end
endmodule
module xt_video_latency #(
 parameter SYS_MHZ=50,WIDTH=1280,HEIGHT=720,MAX_AGE_US=1000000)(
 input wire I_sys_clk,I_sys_rst_n,
 input wire I_cap_clk,I_cap_rst_n,I_raw_sof,I_raw_valid,I_raw_error,
 input wire I_processed_sof,I_processed_valid,
 input wire I_ddr_clk,I_ddr_rst_n,I_wr_en,I_rd_en,input wire[24:0] I_wr_addr,I_rd_addr,
 input wire I_hdmi_clk,I_hdmi_rst_n,I_source_vsync,I_output_de,I_display_error,
 output reg O_update,O_valid,output reg[31:0] O_latency_us,O_min_us,O_max_us,O_frame_id);
 localparam WORDS=WIDTH*HEIGHT*3/16;
 localparam [24:0] BASE0=0,BASE1=7000000,BASE2=14000000,BASE3=21000000;
 reg[31:0] sys_us,sys_gray;reg[7:0] prescale;
 wire[31:0] next_us=sys_us+1'b1;
 always @(posedge I_sys_clk)begin
  if(!I_sys_rst_n)begin sys_us<=0;sys_gray<=0;prescale<=0;end
  else if(prescale==SYS_MHZ-1)begin prescale<=0;sys_us<=next_us;sys_gray<=next_us^(next_us>>1);end
  else prescale<=prescale+1'b1;
 end
 wire[31:0] cap_us,hdmi_us;
 xt_time_decode u_capture_time(I_cap_clk,I_cap_rst_n,sys_gray,cap_us);
 xt_time_decode u_output_time(I_hdmi_clk,I_hdmi_rst_n,sys_gray,hdmi_us);
 reg raw_armed,processed_armed,raw_pending,capture_fault;
 reg[31:0] capture_time,capture_id;
 reg cap_publish;reg[64:0] cap_payload;
 wire cap_busy,cap_overrun,cap_meta_pulse;wire[64:0] cap_meta;
 wire raw_first=I_raw_valid&&(raw_armed||I_raw_sof);
 wire processed_first=I_processed_valid&&(processed_armed||I_processed_sof);
 always @(posedge I_cap_clk)begin
  if(!I_cap_rst_n)begin raw_armed<=0;processed_armed<=0;raw_pending<=0;capture_fault<=0;capture_time<=0;capture_id<=0;cap_publish<=0;cap_payload<=0;end
  else begin
   cap_publish<=0;
   if(cap_overrun||I_raw_error)capture_fault<=1;
   if(I_raw_sof)raw_armed<=1;
   if(I_processed_sof)processed_armed<=1;
   if(raw_first)begin
    raw_armed<=0;raw_pending<=1;capture_time<=cap_us;capture_id<=capture_id+1'b1;
    if(raw_pending&&!processed_first)capture_fault<=1;
   end
   if(processed_first)begin
    processed_armed<=0;raw_pending<=0;cap_publish<=1;
    cap_payload<={(raw_pending||raw_first)&&!capture_fault&&!I_raw_error,
                  raw_first?capture_id+1'b1:capture_id,raw_first?cap_us:capture_time};
   end
  end
 end
 xt_ext_mailbox #(.WIDTH(65))u_capture_meta(
  .I_src_clk(I_cap_clk),.I_src_rst_n(I_cap_rst_n),.I_publish(cap_publish),.I_payload(cap_payload),.O_busy(cap_busy),.O_overrun(cap_overrun),
  .I_dst_clk(I_ddr_clk),.I_dst_rst_n(I_ddr_rst_n),.O_pulse(cap_meta_pulse),.O_payload(cap_meta));
 // Use the source VTC edge (the one used by video_out), not a guessed phase
 // between independent camera and HDMI frame-sync pulses.
 reg source_vs_d,epoch_publish;reg[31:0] hdmi_epoch;
 wire epoch_busy,epoch_overrun,epoch_pulse;wire[31:0] read_epoch;
 always @(posedge I_hdmi_clk)begin
  if(!I_hdmi_rst_n)begin source_vs_d<=0;hdmi_epoch<=0;epoch_publish<=0;end
  else begin source_vs_d<=I_source_vsync;epoch_publish<=0;
   if(source_vs_d&&!I_source_vsync)begin hdmi_epoch<=hdmi_epoch+1'b1;epoch_publish<=1;end
  end
 end
 xt_ext_mailbox #(.WIDTH(32))u_display_epoch(
  .I_src_clk(I_hdmi_clk),.I_src_rst_n(I_hdmi_rst_n),.I_publish(epoch_publish),.I_payload(hdmi_epoch),.O_busy(epoch_busy),.O_overrun(epoch_overrun),
  .I_dst_clk(I_ddr_clk),.I_dst_rst_n(I_ddr_rst_n),.O_pulse(epoch_pulse),.O_payload(read_epoch));
 reg[31:0] slot_time[0:3],slot_id[0:3];reg[3:0] slot_valid;
 reg writing,write_ok;reg[1:0] write_slot,read_slot;
 reg[24:0] next_write_addr;reg[31:0] write_count,last_capture_id;
 reg have_read_epoch,read_active,trace_fault;
 reg read_publish;reg[96:0] read_payload;
 wire read_busy,read_overrun,read_pulse;wire[96:0] read_meta;
 function[1:0] address_slot;input[24:0] a;begin
  address_slot=(a>=BASE3)?3:(a>=BASE2)?2:(a>=BASE1)?1:0;
 end endfunction
 wire write_first=I_wr_en&&(I_wr_addr==BASE0||I_wr_addr==BASE1||I_wr_addr==BASE2||I_wr_addr==BASE3);
 wire read_first=I_rd_en&&(I_rd_addr==BASE0||I_rd_addr==BASE1||I_rd_addr==BASE2||I_rd_addr==BASE3);
 wire[1:0] new_write_slot=address_slot(I_wr_addr),new_read_slot=address_slot(I_rd_addr);
 integer i;
 always @(posedge I_ddr_clk)begin
  if(!I_ddr_rst_n)begin
   slot_valid<=0;writing<=0;write_ok<=0;write_slot<=0;read_slot<=0;next_write_addr<=0;write_count<=0;last_capture_id<=0;
   have_read_epoch<=0;read_active<=0;trace_fault<=0;read_publish<=0;read_payload<=0;
   for(i=0;i<4;i=i+1)begin slot_time[i]<=0;slot_id[i]<=0;end
  end else begin
   read_publish<=0;
   if(epoch_pulse)begin have_read_epoch<=1;read_active<=0;end
   if(read_overrun)trace_fault<=1;
   if(write_first)begin
    slot_valid[new_write_slot]<=0;write_slot<=new_write_slot;writing<=1;
    write_ok<=cap_meta[64]&&cap_meta[63:32]!=last_capture_id;
    slot_time[new_write_slot]<=cap_meta[31:0];slot_id[new_write_slot]<=cap_meta[63:32];
    last_capture_id<=cap_meta[63:32];write_count<=1;next_write_addr<=I_wr_addr+8;
    if(read_active&&new_write_slot==read_slot)begin
     read_payload<={1'b0,read_epoch,slot_id[read_slot],slot_time[read_slot]};read_publish<=1;
    end
   end else if(I_wr_en)begin
    if(!writing||I_wr_addr!=next_write_addr)begin write_ok<=0;slot_valid[write_slot]<=0;end
    next_write_addr<=I_wr_addr+8;write_count<=write_count+1'b1;
    if(writing&&write_count==WORDS-1)begin
     slot_valid[write_slot]<=write_ok&&I_wr_addr==next_write_addr;writing<=0;
    end
   end
   if(read_first)begin
    read_slot<=new_read_slot;read_active<=1;read_publish<=1;
    read_payload<={have_read_epoch&&!trace_fault&&slot_valid[new_read_slot]&&
                   !(write_first&&new_write_slot==new_read_slot),read_epoch,slot_id[new_read_slot],slot_time[new_read_slot]};
   end
  end
 end
 xt_ext_mailbox #(.WIDTH(97))u_read_meta(
  .I_src_clk(I_ddr_clk),.I_src_rst_n(I_ddr_rst_n),.I_publish(read_publish),.I_payload(read_payload),.O_busy(read_busy),.O_overrun(read_overrun),
  .I_dst_clk(I_hdmi_clk),.I_dst_rst_n(I_hdmi_rst_n),.O_pulse(read_pulse),.O_payload(read_meta));
 reg[96:0] display_meta;reg seen_pixel,have_range,display_fault;
 (* ASYNC_REG="TRUE" *) reg cap_fault_meta,cap_fault_sync;
 (* ASYNC_REG="TRUE" *) reg fault_meta,fault_sync;
 wire output_first=I_output_de&&!seen_pixel;
 wire[31:0] measured_age=hdmi_us-display_meta[31:0];
 wire measurement_ok=display_meta[96]&&display_meta[95:64]==hdmi_epoch&&measured_age<MAX_AGE_US&&!fault_sync&&!cap_fault_sync&&!epoch_overrun&&!display_fault&&!I_display_error;
 always @(posedge I_hdmi_clk)begin
  if(!I_hdmi_rst_n)begin display_meta<=0;seen_pixel<=0;have_range<=0;display_fault<=0;cap_fault_meta<=0;cap_fault_sync<=0;fault_meta<=0;fault_sync<=0;O_update<=0;O_valid<=0;O_latency_us<=0;O_min_us<=0;O_max_us<=0;O_frame_id<=0;end
  else begin
   fault_meta<=trace_fault;fault_sync<=fault_meta;cap_fault_meta<=capture_fault;cap_fault_sync<=cap_fault_meta;O_update<=0;
   if(source_vs_d&&!I_source_vsync)begin seen_pixel<=0;display_fault<=0;end
   if(read_pulse)begin
    display_meta<=read_meta;
    if(!read_meta[96]&&read_meta[95:64]==hdmi_epoch)begin O_valid<=0;O_update<=1;end
   end
   if(output_first)begin
    seen_pixel<=1;O_update<=1;O_valid<=measurement_ok;O_frame_id<=display_meta[63:32];
    if(measurement_ok)begin
     O_latency_us<=measured_age;
     if(!have_range||measured_age<O_min_us)O_min_us<=measured_age;
     if(!have_range||measured_age>O_max_us)O_max_us<=measured_age;
     have_range<=1;
    end
   end
   if(I_display_error)begin display_fault<=1;O_valid<=0;O_update<=1;end
   if(fault_sync||cap_fault_sync)O_valid<=0;
  end
 end
endmodule
