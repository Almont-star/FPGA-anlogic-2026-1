// Module: xt_status_formatter; converts alarm count to three BCD digits without / or %.
// Clock/reset: combinational; input must already belong to HDMI domain.
// Resources: bounded shift/add-3 network. TODO(阶段3): extend display format only if OSD space permits.
module xt_status_formatter(input wire[15:0]I_alarm_count,output wire[11:0]O_alarm_bcd);
 function[11:0]F_bcd;input[15:0]I_value;integer i;reg[27:0]v;begin v=0;v[15:0]=I_value;
  for(i=0;i<16;i=i+1)begin if(v[27:24]>=5)v[27:24]=v[27:24]+3;if(v[23:20]>=5)v[23:20]=v[23:20]+3;if(v[19:16]>=5)v[19:16]=v[19:16]+3;v=v<<1;end F_bcd=v[27:16];end endfunction
 assign O_alarm_bcd=F_bcd(I_alarm_count);
endmodule
