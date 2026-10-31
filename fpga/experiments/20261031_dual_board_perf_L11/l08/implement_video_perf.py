from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=R/'video/rtl/image_frame_tx.v';s=p.read_text().replace('input wire [31:0] I_result_frame_id\n','''input wire [31:0] I_result_frame_id,
    output reg [31:0] O_perf_frame_id,O_capture_cycles,O_tx_cycles,O_wait_cycles,O_interval_cycles,
    output reg [2:0] O_perf_flags
''')
pos=s.index('    function [15:0] crc16_byte;')
s=s[:pos]+'''    // 50 MHz wall-clock observations. Capture is release-to-buffer-ready,
    // including next-frame alignment, not sensor exposure time.
    reg [31:0] capture_count,capture_pending,tx_count,wait_count,interval_count;
    reg capture_running,have_interval;
    function [31:0] increment_sat;
        input [31:0] value;
        begin increment_sat=value==32'hffffffff?value:value+1'b1;end
    endfunction
    always @(posedge I_clk)begin
        if(!I_rst_n)begin
            capture_count<=0;capture_pending<=0;tx_count<=0;wait_count<=0;interval_count<=0;
            capture_running<=1;have_interval<=0;O_perf_flags<=0;O_perf_frame_id<=0;
            O_capture_cycles<=0;O_tx_cycles<=0;O_wait_cycles<=0;O_interval_cycles<=0;
        end else begin
            interval_count<=increment_sat(interval_count);
            if(capture_running)capture_count<=increment_sat(capture_count);
            if(O_release)begin capture_count<=0;capture_running<=1;end
            if(state==IDLE && I_frame_ready)begin
                capture_pending<=capture_count;capture_running<=0;tx_count<=0;wait_count<=0;
            end else begin
                if(state>=HEADER && state<=DRAIN)tx_count<=increment_sat(tx_count);
                if(state==WAIT_REPLY)wait_count<=increment_sat(wait_count);
            end
            if(state==WAIT_REPLY && ack_seen && I_result_valid && I_result_frame_id==frame_id && !byte_fault && !failed)begin
                O_perf_frame_id<=frame_id;O_capture_cycles<=capture_pending;
                O_tx_cycles<=tx_count;O_wait_cycles<=increment_sat(wait_count);
                O_interval_cycles<=have_interval?increment_sat(interval_count):0;
                O_perf_flags<={attempts>1,have_interval,1'b1};
                have_interval<=1;interval_count<=0;
            end
        end
    end

'''+s[pos:];p.write_text(s)
p=R/'video/rtl/cnn_roi_overlay.v';s=p.read_text().replace('input wire [15:0] I_age_ms,','''input wire [15:0] I_age_ms,
    input wire [31:0] I_frame_id,I_perf_frame_id,I_capture_cycles,I_tx_cycles,I_wait_cycles,I_interval_cycles,
    input wire [2:0] I_perf_flags,''')
s=s.replace('reg [50:0] conversion_fields,published_fields;','reg [245:0] conversion_fields,published_fields;') #51 + frameid32 + perfid32 +128 +3=246
s=s.replace('end else if(!digit_busy)begin','end else if(!digit_busy && (!I_display_valid || (I_frame_id==I_perf_frame_id && I_perf_flags[0])))begin')
# Must not convert when idle but waiting, otherwise else branch executes! 
s=s.replace('        end else begin\n            infer_work', '        end else if(digit_busy)begin\n            infer_work',1)
s=s.replace('I_x,I_y,I_width,I_height};','I_x,I_y,I_width,I_height,I_frame_id,I_perf_frame_id,I_capture_cycles,I_tx_cycles,I_wait_cycles,I_interval_cycles,I_perf_flags};',1)
s=s.replace('localparam PAYLOAD_BITS=91;','localparam PAYLOAD_BITS=286;')
s=s.replace('wire [19:0] infer_digits,age_digits;','''wire [19:0] infer_digits,age_digits;
    wire [31:0] result_frame,perf_frame,cap_cycles,tx_cycles,wait_cycles,interval_cycles;
    wire [2:0] perf_flags;''')
s=s.replace('bx,by,bw,bh,infer_digits,age_digits}=displayed;','bx,by,bw,bh,result_frame,perf_frame,cap_cycles,tx_cycles,wait_cycles,interval_cycles,perf_flags,infer_digits,age_digits}=displayed;')
s=s.replace('    always @*begin\n        character=32;', '    reg [239:0] perf_text;\n    reg [31:0] hex_value;\n    always @*begin\n        perf_text="                              ";hex_value=0;\n        character=32;')
# Two additional rows, raw cycles in hex avoid a divider or longer decimal conversion.
needle='''        bitmap=glyph(character);'''
s=s.replace(needle,'''        if(perf_flags[0] && result_frame==perf_frame && x>=24 && x<504 && y>=132 && y<164)begin
            character_index=text_x[8:4];text_col=text_x[3:1];text_row=(y<146?(y-132):(y-150))>>1;
            if(y<146)begin
                perf_text="CAP:         TX:              ";
                hex_value=character_index<12?cap_cycles:tx_cycles;
            end else begin
                perf_text="WAIT:         UPD:            ";
                hex_value=character_index<13?wait_cycles:interval_cycles;
            end
            character=perf_text[239-character_index*8-:8];
            if(y<146 && ((character_index>=4 && character_index<=11)||(character_index>=16 && character_index<=23)))begin
                digit=hex_value>>((character_index<12?11-character_index:23-character_index)*4);
                character=digit<10?48+digit:65+digit-10;
            end
            if(y>=150 && ((character_index>=5 && character_index<=12)||(character_index>=18 && character_index<=25)))begin
                digit=hex_value>>((character_index<13?12-character_index:25-character_index)*4);
                character=digit<10?48+digit:65+digit-10;
            end
            if(y>=146 && y<150)character=32;
        end
'''+needle)
p.write_text(s)
p=R/'video/integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v';s=p.read_text(encoding='utf-8');s=s.replace('wire [31:0] S_cnn_expected_id;','''wire [31:0] S_perf_frame,S_capture_cycles,S_tx_cycles,S_wait_cycles,S_interval_cycles;
wire [2:0] S_perf_flags;
wire [31:0] S_cnn_expected_id;''');s=s.replace('.I_result_valid(S_cnn_packet_valid),.I_result_frame_id(S_cnn_frame_id));','''.I_result_valid(S_cnn_packet_valid),.I_result_frame_id(S_cnn_frame_id),
    .O_perf_frame_id(S_perf_frame),.O_capture_cycles(S_capture_cycles),.O_tx_cycles(S_tx_cycles),
    .O_wait_cycles(S_wait_cycles),.O_interval_cycles(S_interval_cycles),.O_perf_flags(S_perf_flags));''');s=s.replace('.I_inference_ms(S_cnn_inference_ms),.I_age_ms(S_cnn_age),','''.I_inference_ms(S_cnn_inference_ms),.I_age_ms(S_cnn_age),
        .I_frame_id(S_cnn_frame_id),.I_perf_frame_id(S_perf_frame),.I_perf_flags(S_perf_flags),
        .I_capture_cycles(S_capture_cycles),.I_tx_cycles(S_tx_cycles),.I_wait_cycles(S_wait_cycles),.I_interval_cycles(S_interval_cycles),''');p.write_text(s,encoding='utf-8')
# Legacy standalone overlay tests have no profile producer.
for p in (R/'video/tests').glob('*.v'):
 s=p.read_text()
 if 'cnn_roi_overlay ' in s and '.I_perf_flags' not in s:
  s=s.replace('.I_age_ms(age),',".I_age_ms(age),.I_frame_id(32'd0),.I_perf_frame_id(32'd0),.I_perf_flags(3'd1),.I_capture_cycles(32'd0),.I_tx_cycles(32'd0),.I_wait_cycles(32'd0),.I_interval_cycles(32'd0),")
  p.write_text(s)
