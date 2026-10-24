// SC500 control in the existing 24MHz configuration domain. Gain values are
// lookup-table indices, not dB. Sensor writes remain owned by uicfgcs500_720p.
module xt_auto_exposure #(
 // Provisional room calibration; measured fixed-baseline mean was 54/255.
 parameter TARGET=56,DEADBAND=6,EXP_MIN=2,EXP_MAX=1990,GAIN_MIN=16,GAIN_MAX=80,
 parameter BASE_EXP=1990,BASE_GAIN=80,UPDATE_FRAMES=4,SETTLE_FRAMES=2,
 parameter TIMEOUT_CYCLES=6000000,STATS_TIMEOUT_CYCLES=24000000)(
 input wire I_clk,I_rst_n,I_enable,I_cam_done,I_cfg_done,
 input wire I_stats_pulse,I_stats_valid,input wire[7:0] I_mean,
 output reg O_req,output reg[15:0] O_exp,O_gain,
 output reg[2:0] O_status,output reg[7:0] O_mean,input wire I_cfg_error);
 // 0=fixed,1=adjusting,2=stable,3=limited,4=waiting,5=fault.
 (* ASYNC_REG="TRUE" *) reg enable_meta,enable_sync;
 reg previous_enable,busy,saw_busy,fault,restore_pending;
 reg[31:0] timer,stats_age;
 reg[7:0] frames,settle,bad_frames;
 reg[15:0] next_exp,next_gain,step;
 reg[2:0] next_status;
 always @*begin
  step=O_exp>>3;if(step<2)step=2;
  next_exp=O_exp;next_gain=O_gain;next_status=2;
  if(I_mean<TARGET-DEADBAND)begin
   next_status=1;
   if(O_exp<EXP_MAX)next_exp=(O_exp+step>EXP_MAX)?EXP_MAX:O_exp+step;
   else if(O_gain<GAIN_MAX)next_gain=(O_gain+4>GAIN_MAX)?GAIN_MAX:O_gain+4;
   else next_status=3;
  end else if(I_mean>TARGET+DEADBAND)begin
   next_status=1;
   if(O_gain>GAIN_MIN)next_gain=(O_gain<GAIN_MIN+4)?GAIN_MIN:O_gain-4;
   else if(O_exp>EXP_MIN)next_exp=(O_exp<EXP_MIN+step)?EXP_MIN:O_exp-step;
   else next_status=3;
  end
 end
 always @(posedge I_clk)begin
  if(!I_rst_n)begin
   enable_meta<=1;enable_sync<=1;previous_enable<=1;
   O_req<=0;O_exp<=BASE_EXP;O_gain<=BASE_GAIN;O_status<=4;O_mean<=0;
   busy<=0;saw_busy<=0;fault<=0;restore_pending<=0;timer<=0;stats_age<=0;frames<=0;settle<=SETTLE_FRAMES;bad_frames<=0;
  end else begin
   enable_meta<=I_enable;enable_sync<=enable_meta;previous_enable<=enable_sync;O_req<=0;
   if(I_cam_done&&stats_age<STATS_TIMEOUT_CYCLES)stats_age<=stats_age+1'b1;
   if(I_stats_pulse)begin
    if(I_stats_valid)begin stats_age<=0;bad_frames<=0;O_mean<=I_mean;end
    else if(bad_frames<255)bad_frames<=bad_frames+1'b1;
   end
   if(enable_sync!=previous_enable)begin
    frames<=0;settle<=SETTLE_FRAMES;
    if(!enable_sync)begin restore_pending<=1;fault<=0;end
   end
   if(busy)begin
    timer<=timer+1'b1;
    if(!I_cfg_done)saw_busy<=1;
    if(saw_busy&&I_cfg_error)begin busy<=0;fault<=1;timer<=0;end
    else if(saw_busy&&I_cfg_done)begin busy<=0;timer<=0;settle<=SETTLE_FRAMES;end
    else if(timer>=TIMEOUT_CYCLES-1)begin busy<=0;fault<=1;end
    O_status<=4;
   end else if(!I_cam_done)O_status<=4;
   else if(restore_pending)begin
    if(I_cfg_done)begin
     O_exp<=BASE_EXP;O_gain<=BASE_GAIN;O_req<=1;busy<=1;saw_busy<=0;timer<=0;
     fault<=0;restore_pending<=0;bad_frames<=0;stats_age<=0;O_status<=4;
    end else begin
     if(timer>=TIMEOUT_CYCLES-1)begin fault<=1;restore_pending<=0;timer<=0;end
     else timer<=timer+1'b1;
    end
   end else if(fault||I_cfg_error)begin fault<=1;O_status<=5;end
   else if(!I_cfg_done)begin
    O_status<=4;
    if(timer>=TIMEOUT_CYCLES-1)begin fault<=1;timer<=0;end
    else timer<=timer+1'b1;
   end
   else if(!enable_sync)begin O_status<=0;frames<=0;timer<=0;end
   else if(stats_age>=STATS_TIMEOUT_CYCLES||bad_frames>=4)begin fault<=1;O_status<=5;end
   else if(I_stats_pulse&&I_stats_valid)begin
    if(settle!=0)begin settle<=settle-1'b1;O_status<=4;end
    else if(frames<UPDATE_FRAMES-1)frames<=frames+1'b1;
    else if(I_cfg_done)begin
     frames<=0;O_status<=next_status;
     if(next_exp!=O_exp||next_gain!=O_gain)begin
      O_exp<=next_exp;O_gain<=next_gain;O_req<=1;busy<=1;saw_busy<=0;timer<=0;O_status<=4;
     end
    end
   end
  end
 end
endmodule
