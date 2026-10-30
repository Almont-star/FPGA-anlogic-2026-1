from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=R/'video/rtl/cnn_result_rx.v';s=p.read_text();s=s.replace('parameter integer FRESH_CYCLES=100000000,','parameter integer FRESH_CYCLES=100000000,\n    parameter integer DISPLAY_CYCLES=500000000,');s=s.replace('output reg O_update,O_fresh,O_packet_valid,','output reg O_update,O_fresh,O_packet_valid,\n    output reg O_display_valid,O_stale,');s=s.replace('gap_timer,fresh_timer,age_tick,','gap_timer,fresh_timer,display_timer,age_tick,');s=s.replace('index<=0;gap_timer<=0;fresh_timer<=0;age_tick<=0;','index<=0;gap_timer<=0;fresh_timer<=0;display_timer<=0;age_tick<=0;');s=s.replace('O_update<=0;O_fresh<=0;O_packet_valid<=0;O_state','O_display_valid<=0;O_stale<=0;\n            O_update<=0;O_fresh<=0;O_packet_valid<=0;O_state');s=s.replace('            if(O_fresh) begin','''            if(O_display_valid) begin
                if(display_timer>=DISPLAY_CYCLES-1)begin
                    O_display_valid<=0;O_stale<=0;O_identity<=0;O_warning<=0;
                    O_x<=0;O_y<=0;O_width<=0;O_height<=0;O_update<=1;
                end else begin
                    display_timer<=display_timer+1'b1;
                    if(display_timer>=FRESH_CYCLES-1)O_stale<=1;
                end
            end
            if(O_fresh) begin''');s=s.replace('O_fresh<=0;O_state<=5;O_update<=1;','''O_fresh<=0;O_state<=5;O_update<=1;O_display_valid<=0;O_stale<=0;
                O_identity<=0;O_warning<=0;O_x<=0;O_y<=0;O_width<=0;O_height<=0;''');s=s.replace('O_state<=packet[4][2:0];O_identity<=0;O_warning<=0;','O_display_valid<=0;O_stale<=0;\n                                O_state<=packet[4][2:0];O_identity<=0;O_warning<=0;');s=s.replace('O_state<=packet[4][2:0];O_identity<=packet[5][1:0];','O_display_valid<=face;O_stale<=0;display_timer<=0;\n                                O_state<=packet[4][2:0];O_identity<=packet[5][1:0];');p.write_text(s)
p=R/'video/rtl/cnn_roi_overlay.v';s=p.read_text();s=s.replace('input wire I_src_clk,I_src_rst_n,I_fresh,','input wire I_src_clk,I_src_rst_n,I_fresh,I_display_valid,I_stale,');s=s.replace('    // Decimal conversion','    reg [50:0] conversion_fields,published_fields;\n    // Decimal conversion');s=s.replace('digit_step<=0;digit_busy<=0;','digit_step<=0;digit_busy<=0;conversion_fields<=0;published_fields<=0;',1);s=s.replace('end else if(!digit_busy)begin','''end else if(!digit_busy)begin
            conversion_fields<={I_display_valid,I_stale,I_fresh,I_state,I_identity,I_warning,I_x,I_y,I_width,I_height};''');s=s.replace('if(digit_step==16)begin','if(digit_step==16)begin\n                published_fields<=conversion_fields;');s=s.replace('localparam PAYLOAD_BITS=89;','localparam PAYLOAD_BITS=91;');s=s.replace('wire [PAYLOAD_BITS-1:0] source_payload={I_fresh,I_state,I_identity,I_warning,\n        I_x,I_y,I_width,I_height,infer_bcd,age_bcd};','wire [PAYLOAD_BITS-1:0] source_payload={published_fields,infer_bcd,age_bcd};');s=s.replace('wire fresh;wire','wire display_valid,stale,fresh;wire');s=s.replace('assign {fresh,state','assign {display_valid,stale,fresh,state');s=s.replace('wire face=fresh &&','wire face=display_valid &&');s=s.replace('(x<bx+3 || {1\'b0,x}+3>=right || y<by+3 || {1\'b0,y}+3>=bottom);',"((x<bx+3 || {1'b0,x}+3>=right) && (!stale || !y[3]) ||\n         (y<by+3 || {1'b0,y}+3>=bottom) && (!stale || !x[3]));");s=s.replace("wire [23:0] color=warning?", "wire [23:0] color=stale?24'hffbf00:warning?");s=s.replace('        if(fresh)case(state)','''        if(stale && face)begin
            case(identity)
                1:status_text="LAST ai_test                  ";
                2:status_text="LAST wangyao                  ";
                3:status_text="LAST zhoujinhao               ";
                default:status_text="LAST UNKNOWN                  ";
            endcase
        end else if(fresh)case(state)''');p.write_text(s)
# Wire the new display semantics into every L08 use, including legacy tests.
for p in (R/'video').rglob('*.v'):
 if p.name in ('cnn_roi_overlay.v','cnn_result_rx.v'):continue
 s=p.read_text();old=s
 # Wrapper and transaction test use the same signals for the two modules.
 if 'cnn_result_rx #' in s or 'cnn_result_rx u_' in s:
  import re
  for m in list(re.finditer(r'cnn_result_rx\s*(?:#\([\s\S]*?\)\s*)?\w+\s*\(([\s\S]*?)\);',s))[::-1]:
   body=m.group(1);f=re.search(r'\.O_fresh\((\w+)\)',body)
   if not f:continue
   name=f.group(1);dv=name+'_display';st=name+'_stale'
   s=s[:m.start()]+s[m.start():m.end()].replace('.O_fresh('+name+')','.O_fresh('+name+'),.O_display_valid('+dv+'),.O_stale('+st+')')+s[m.end():]
   # Declarations may appear after instance in Verilog, but never implicit width.
   pos=s.index('\n',s.index('module '))+1
   # use declarations immediately before this instance instead (after module ports)
   inst=s.index('cnn_result_rx',pos);s=s[:inst]+'wire '+dv+','+st+';\n    '+s[inst:]
   s=s.replace('.I_fresh('+name+')','.I_fresh('+name+'),.I_display_valid('+dv+'),.I_stale('+st+')')
 if 'cnn_roi_overlay' in s:
  import re
  s=re.sub(r'\.I_fresh\(([^)]+)\)(?!,\.I_display_valid)',r'.I_fresh(\1),.I_display_valid(\1),.I_stale(1\'b0)',s)
 if s!=old:p.write_text(s)
