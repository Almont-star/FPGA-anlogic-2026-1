"""Check frozen P5 build input hashes and all TD File references (no project mutation)."""
from pathlib import Path
import argparse,hashlib,json,re

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[3]/'fpga/sc520/p5')
    ap.add_argument('--relocated',action='store_true',help='Allow only the TD Project Path attribute to change')
    args=ap.parse_args();root=args.root.resolve()
    manifest=json.loads((root/'source_snapshot_manifest.json').read_text(encoding='utf-8-sig'))
    project=root/'color_tone/fpga/xt_vision/td_project/camera_to_dsi_display.al'
    altered=[]
    for entry in manifest:
        p=root/'color_tone'/entry['Path']
        if hashlib.sha256(p.read_bytes()).hexdigest()!=entry['SHA256'].lower():altered.append(p)
    if altered and (not args.relocated or altered!=[project]):
        raise ValueError('Build input hash mismatch: '+str(altered))
    text=project.read_text(encoding='utf-8-sig')
    normalized=re.sub(r'(<Project\b[^>]*\bPath=")[^"]*(")',r'\1__RELOCATED__\2',text,count=1)
    assert hashlib.sha256(normalized.encode()).hexdigest()=='843d31eafd0b9b13e25c50a4df1c7ba48b4965bfd4cfadfd0f54fb7f8679155a','Project changed beyond relocation metadata'
    refs=re.findall(r'<File Path="([^"]+)"',text)
    for ref in refs:
        target=(project.parent/ref).resolve()
        assert target.is_relative_to(root) and target.is_file(),ref
    if args.relocated:
        actual=re.search(r'<Project\b[^>]*\bPath="([^"]+)"',text)[1]
        assert Path(actual).resolve()==project.parent
    print('PASS:',len(manifest),'build hashes;',len(refs),'local TD references;',len(altered),'relocated metadata file(s)')

if __name__=='__main__':main()
