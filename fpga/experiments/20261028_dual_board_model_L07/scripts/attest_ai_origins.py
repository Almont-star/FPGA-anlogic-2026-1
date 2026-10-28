"""Attest every original AI TD input against the frozen build, including exact known path/BRAM rewrites."""
from pathlib import Path
import argparse,hashlib,json,re
R=Path(__file__).resolve().parents[1];AI=R/'extracted/fpga2'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--tag',required=True);a=ap.parse_args();b=R/'builds'/('ai_'+a.tag);snap=b/'inputs';meta=json.loads((b/'input_manifest.json').read_text());origin={};transformed={};pdir=snap/'fpga/xt_vision/td_project'
 for rel,h in meta['sources'].items():
  if not rel.startswith(('fpga/','firmware/','third_party/')):continue
  source=AI/rel;target=snap/rel;assert sha(target)==h,'frozen source changed '+rel;assert source.is_file(),'missing original '+rel;origin[rel]=sha(source)
  if rel=='fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v':
   text=source.read_text();text=re.sub(r'parameter FIRMWARE="[^"]+"',f'parameter FIRMWARE="{(snap/"build/core/firmware.hex").as_posix()}"',text);text=re.sub(r'parameter BRAM_WORDS=\d+',f'parameter BRAM_WORDS={meta["bram_kib"]*256}',text)
   assert target.read_bytes()==text.replace('\r\n','\n').encode(),'unapproved top rewrite';transformed[rel]='FIRMWARE absolute path and BRAM_WORDS only'
  elif rel=='fpga/xt_vision/td_project/camera_to_dsi_display.al':
   text=re.sub(r'(<Project[^>]* Path=")[^"]+',lambda m:m[1]+pdir.as_posix(),source.read_text())
   def path(m):
    resolved=(pdir/m[1]).resolve();assert resolved.is_relative_to(snap.resolve()) and resolved.exists();return '<File Path="'+resolved.as_posix()+'"'
   text=re.sub(r'<File Path="([^"]+)"',path,text);assert target.read_bytes()==text.replace('\r\n','\n').encode(),'unapproved project rewrite';transformed[rel]='project absolute paths only'
  else:assert origin[rel]==h,'current original differs '+rel
 if 'origin_sources' in meta:assert origin==meta['origin_sources'],'origin currentness mismatch'
 report={'passed':True,'scope':'ALL_CURRENT_ORIGINALS_MATCH_FROZEN_INPUTS_WITH_EXACT_TRANSFORMS','build':a.tag,'input_manifest_sha256':sha(b/'input_manifest.json'),'origin_sources':origin,'known_transformations':transformed};out=b/'origin_manifest.json'
 if out.exists():assert json.loads(out.read_text())==report,'existing attestation differs'
 else:out.write_text(json.dumps(report,indent=2))
 print(out)
if __name__=='__main__':main()
