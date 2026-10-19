"""Verify Release assets or restore indexed SC520 experiments without changing originals."""
from pathlib import Path,PurePosixPath
from zipfile import ZipFile
from io import BytesIO
import argparse,hashlib,json

def sha(path):
    h=hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda:f.read(1024*1024),b''):h.update(block)
    return h.hexdigest()

class Archive:
    def __init__(self,assets):self.assets=assets;self.outer={};self.inner={}
    def read(self,record):
        loc=record['location'];name=loc['asset']
        if name not in self.outer:self.outer[name]=ZipFile(self.assets/name)
        z=self.outer[name]
        if 'member' in loc:
            key=(name,loc['path'])
            if key not in self.inner:self.inner[key]=ZipFile(BytesIO(z.read(loc['path'])))
            data=self.inner[key].read(loc['member'])
        else:data=z.read(loc['path'])
        if len(data)!=record['bytes'] or hashlib.sha256(data).hexdigest()!=record['sha256']:
            raise ValueError('Indexed content mismatch: '+record['path'])
        return data
    def close(self):
        for z in [*self.inner.values(),*self.outer.values()]:z.close()

def safe_destination(root,name):
    p=PurePosixPath(name)
    if p.is_absolute() or '..' in p.parts or '\\' in name or ':' in name:
        raise ValueError('Unsafe index path: '+name)
    target=(root/Path(*p.parts)).resolve()
    if not target.is_relative_to(root):raise ValueError('Path escapes destination: '+name)
    return target

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('action',choices=['verify','restore'])
    ap.add_argument('--assets',required=True,type=Path)
    ap.add_argument('--manifest',type=Path,default=Path(__file__).resolve().parents[1]/'archive_manifest.json')
    ap.add_argument('--destination',type=Path)
    ap.add_argument('--experiment',help='Original experiment directory basename; omit for all 17')
    args=ap.parse_args()
    c=json.loads(args.manifest.read_text(encoding='utf-8-sig'))
    for a in c['assets']:
        p=args.assets/a['name']
        if p.stat().st_size!=a['bytes'] or sha(p)!=a['sha256']:
            raise ValueError('Asset mismatch: '+a['name'])
    records=c['files']
    if args.experiment:
        valid={Path(e['original_path']).name for e in c['experiments']}
        if args.experiment not in valid:raise ValueError('Unknown experiment')
        prefix='fpga/experiments/'+args.experiment+'/'
        records=[r for r in records if r['path'].startswith(prefix)]
    root=None
    if args.action=='restore':
        if args.destination is None:ap.error('restore requires --destination')
        root=args.destination.resolve()
        # Check every existing target before any write; never replace differing content.
        for r in records:
            p=safe_destination(root,r['path'])
            if p.exists() and (not p.is_file() or sha(p)!=r['sha256']):
                raise ValueError('Refusing to replace existing different content: '+str(p))
    archive=Archive(args.assets)
    try:
        for r in records:
            data=archive.read(r)
            if root is not None:
                p=safe_destination(root,r['path'])
                if not p.exists():
                    p.parent.mkdir(parents=True,exist_ok=True)
                    with p.open('xb') as f:f.write(data)
        print('PASS:',len(c['assets']),'assets;',len(records),'indexed files;',args.action)
    finally:archive.close()

if __name__=='__main__':main()
