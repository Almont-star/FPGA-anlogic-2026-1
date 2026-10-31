from pathlib import Path
R=Path.cwd();p=R/'video/rtl/cnn_result_rx.v';s=p.read_text().replace('!I_result_accept && !I_result_cancel)', '!I_result_accept && !I_result_cancel && !I_link_error)');p.write_text(s)
s=(R/'video/tests/tb_video_result_v4.v').read_text();s=s[:s.index(' initial begin')];s=s.replace('tb_video_result_v4','tb_video_retention_L08').replace('.FRESH_CYCLES(6000)', '.FRESH_CYCLES(12000),.DISPLAY_CYCLES(60000)').replace('.AGE_TICK_CYCLES(10)', '.AGE_TICK_CYCLES(6)')
s+=''' initial begin
  repeat(4)@(negedge clk);rst=1;repeat(4)@(negedge clk);
  authorize(1);initpkt(1,1,1,0);sendpkt(0);checkcount(1);
  if(!fresh || !fresh_display || fresh_stale)$fatal(1,"fresh display");
  wait(dut.display_timer==11999);@(negedge clk);
  if(!fresh || fresh_stale)$fatal(1,"2s early transition");
  @(negedge clk);if(fresh || !fresh_display || !fresh_stale || identity!=1 || warn)$fatal(1,"2s stale transition/alarm");
  sendpkt(0);checkcount(1);authorize(1);sendpkt(0);checkcount(1);
  if(dut.display_timer<18000)$fatal(1,"duplicate refreshed clock");
  authorize(2);initpkt(3,1,2,1);sendpkt(0);checkcount(1);
  initpkt(2,1,2,1);sendpkt(1);checkcount(1);
  if(!fresh_stale || identity!=1 || dut.display_timer<24000)$fatal(1,"bad/wrong transaction changed result");
  wait(dut.display_timer==59999);@(negedge clk);
  if(!fresh_display)$fatal(1,"10s early expiry");
  @(negedge clk);if(fresh_display || fresh_stale || identity || w || h)$fatal(1,"10s clear");
  initpkt(2,1,2,1);sendpkt(0);checkcount(2);
  if(!fresh_display || !fresh || fresh_stale || identity!=2 || !warn || age>10)$fatal(1,"replacement");
  authorize(3);initpkt(3,0,0,0);sendpkt(0);checkcount(3);
  if(fresh_display || fresh_stale || identity || w || h || state!=0)$fatal(1,"no face clear");
  authorize(4);initpkt(4,1,3,1);sendpkt(0);checkcount(4);
  authorize(5);initpkt(5,3,0,0);sendpkt(0);checkcount(5);
  if(fresh_display || identity || w || h || state!=3)$fatal(1,"quality clear");
  authorize(6);initpkt(6,1,1,0);sendpkt(0);checkcount(6);
  link_error=1;@(negedge clk);link_error=0;
  if(fresh_display || identity || w || h || fresh || state!=5)$fatal(1,"link timeout clear");
  authorize(7);initpkt(7,1,2,1);sendpkt(0);checkcount(7);
  initpkt(0,6,0,0);p[7]=8'h80;
  for(i=20;i<36;i=i+1)p[i]=0;sendpkt(0);checkcount(7);
  if(fresh_display || identity || w || h || state!=6)$fatal(1,"inference event clear");
  authorize(8);initpkt(8,1,1,0);sendpkt(0);checkcount(8);
  rst=0;@(negedge clk);if(fresh_display || fresh_stale || identity || w || h)$fatal(1,"reset clear");
  $display("PASS tb_video_retention_L08 boundaries, age, replacement, duplicate/bad/wrong, no face/quality/fault/link/reset, unchanged handshake/freshness");$finish;
 end
 initial begin #3000000;$fatal(1,"watchdog");end
endmodule
''';(R/'video/tests/tb_video_retention_L08.v').write_text(s)
p=R/'video/tests/tb_video_overlay_v4.v';s=p.read_text().replace('reg clk=0,src=0,','reg stale=0,display_valid=0;\n reg clk=0,src=0,').replace('.I_display_valid(fresh),.I_stale(1\'b0)', '.I_display_valid(display_valid || fresh),.I_stale(stale)')
s=s.replace('  state=0;warning=0;', '''  fresh=0;display_valid=1;stale=1;id=2;state=1;age=2345;frame;frame;
  if(dut.status_text!=="LAST wangyao                  " || dut.age_digits!==20'h02345)$fatal(1,"LAST and receive age");
  sample(300,200,24'hffbf00);sample(300,208,24'h123456);
  sample(304,200,24'h123456);sample(320,200,24'hffbf00);
  stale=0;display_valid=0;fresh=1;
  state=0;warning=0;''')
# 200 has y[3]=1, pick y=224 on vertical dash instead.
s=s.replace("sample(300,200,24'hffbf00);sample(300,208,24'h123456);", "sample(300,224,24'hffbf00);sample(300,216,24'h123456);")
p.write_text(s)
p=R/'video/scripts/run_video_protocol.py';s=p.read_text().replace("'tb_video_golden_v4']", "'tb_video_golden_v4','tb_video_retention_L08']").replace("len(report['tests'])==4", "len(report['tests'])==len(TESTS)");p.write_text(s)
