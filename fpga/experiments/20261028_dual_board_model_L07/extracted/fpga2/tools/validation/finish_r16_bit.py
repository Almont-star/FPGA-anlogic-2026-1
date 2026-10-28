"""Finish bitgen ONLY after offline tests, routed timing and frozen inputs pass."""
from pathlib import Path
import re,subprocess
from make_r16_release import ROOT,BUILD,OUT,proofs,sha
def main():
    proofs(require_bit=False)
    p=BUILD/'phy_1';bit=p/'camera_to_dsi_display.bit';assert not bit.exists(),'Do not overwrite a bit'
    cfg=p/'settings.cfg';saved=p/'route_settings_frozen.cfg';assert not saved.exists()
    text=cfg.read_text(encoding='utf-8');saved.write_text(text,encoding='utf-8')
    text=text.replace('set start_step opt_place','set start_step bitgen').replace('set end_step opt_route','set end_step bitgen')
    cfg.write_text(text,encoding='utf-8')
    td=Path('D:/Anlogic/TD_6.2.1_SP1_6.2.178.840')
    with (p/'bitgen_console.log').open('w',encoding='utf-8') as log:
        r=subprocess.run([str(td/'bin/td_commands_prompt.exe'),(td/'scripts/DefaultFlow.tcl').as_posix()],cwd=p,stdout=log,stderr=subprocess.STDOUT,timeout=300)
    assert r.returncode==0 and (p/'.bitgen.end.f').is_file() and bit.is_file()
    assert not re.search(r'ERROR:|CRITICAL-WARNING:',(p/'bitgen_console.log').read_text())
    proofs(require_bit=False)
    print(str(bit));print('SHA256 '+sha(bit).upper())
if __name__=='__main__':main()
