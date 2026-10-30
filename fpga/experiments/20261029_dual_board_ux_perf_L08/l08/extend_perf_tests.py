from pathlib import Path
R=Path.cwd();p=R/'video/rtl/image_frame_tx.v';s=p.read_text().replace('&& !byte_fault && !failed)begin','&& !byte_fault)begin');p.write_text(s)
p=R/'video/tests/tb_video_transaction_v4.v';s=p.read_text().replace('wire[7:0]read_data=', 'wire[31:0]perf_id,cap_c,tx_c,wait_c,interval_c;wire[2:0]perf_flags;\n wire[7:0]read_data=')
s=s.replace('.I_result_frame_id(result_id));', '.I_result_frame_id(result_id),.O_perf_frame_id(perf_id),.O_capture_cycles(cap_c),.O_tx_cycles(tx_c),.O_wait_cycles(wait_c),.O_interval_cycles(interval_c),.O_perf_flags(perf_flags));',1)
s=s.replace('  repeat(25)@(negedge clk);id=22;', '''  if(perf_id!=21 || perf_flags!=1 || cap_c<20 || tx_c==0 || wait_c<6400 || interval_c!=0)$fatal(1,"first complete video profile");
  repeat(25)@(negedge clk);id=22;''')
s=s.replace('  repeat(25)@(negedge clk);id=23;', '''  if(perf_id!=22 || perf_flags!=7 || tx_c==0 || wait_c<10000 || interval_c==0)$fatal(1,"retry/interval profile");
  repeat(25)@(negedge clk);id=23;''')
s=s.replace('  $display("PASS tb_video_transaction_v4', '  if(perf_id!=22)$fatal(1,"timeout/cancel replaced completed profile");\n  $display("PASS tb_video_transaction_v4')
p.write_text(s)
