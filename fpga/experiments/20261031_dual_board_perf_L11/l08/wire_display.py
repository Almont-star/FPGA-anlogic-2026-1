from pathlib import Path
import re
R=Path(__file__).resolve().parents[1]
for p in (R/'video').rglob('*.v'):
 if p.name in ('cnn_result_rx.v','cnn_roi_overlay.v'):continue
 raw=p.read_bytes()
 try:s=raw.decode('utf-8')
 except UnicodeDecodeError:continue
 old=s;s=s.replace("1\\'b0","1'b0")
 for m in list(re.finditer(r'cnn_result_rx\s*(?:#\([\s\S]*?\)\s*)?\w+\s*\(([\s\S]*?)\);',s))[::-1]:
  body=m.group(1);f=re.search(r'\.O_fresh\((\w+)\)',body)
  if not f or '.O_display_valid' in body:continue
  name=f.group(1);dv=name+'_display';st=name+'_stale'
  s=s[:m.start()]+'wire '+dv+','+st+';\n    '+s[m.start():m.end()].replace('.O_fresh('+name+')','.O_fresh('+name+'),.O_display_valid('+dv+'),.O_stale('+st+')')+s[m.end():]
  s=s.replace('.I_fresh('+name+')','.I_fresh('+name+'),.I_display_valid('+dv+'),.I_stale('+st+')')
 if 'cnn_roi_overlay' in s:
  s=re.sub(r'\.I_fresh\(([^)]+)\)(?!,\.I_display_valid)',lambda m:m.group(0)+",.I_display_valid("+m.group(1)+"),.I_stale(1'b0)",s)
 if s!=old:p.write_bytes(s.encode('utf-8'))
