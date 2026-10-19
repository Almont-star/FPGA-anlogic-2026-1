from pathlib import Path
import re
root=Path(__file__).resolve().parent
project=root/'color_tone/fpga/xt_vision/td_project/camera_to_dsi_display.al'
text=project.read_text(encoding='utf-8-sig')
for reference in re.findall(r'<File Path="([^"]+)"',text):
    target=(project.parent/reference).resolve()
    assert target.is_relative_to(root) and target.is_file(),reference
text=re.sub(r'(<Project\b[^>]*\bPath=")[^"]*(")',lambda m:m[1]+project.parent.as_posix()+m[2],text,count=1)
project.write_text(text,encoding='utf-8')
print('P5 project paths verified:',project)
