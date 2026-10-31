"""Maintainer: fetch OUR compiled firmware/reports, never model/photo data.

Read-only on the server. Uses existing SSH key/known_hosts; no board access.
"""
import hashlib
import json
import stat
from pathlib import Path,PurePosixPath
import paramiko

ROOT=Path(__file__).resolve().parents[1]
REMOTE=PurePosixPath('/mnt/mydrive/users/wangyao/fpga/b_board')
FILES=[f'build/firmware.{s}' for s in ('hex','bin','elf','map')]+['build/firmware_manifest.json']
FILES += [f'evidence/rtl/{t}_{s}.log' for t in ('uart','cache','ddr_bridge','firmware') for s in ('compile','run')]
FILES += [f'evidence/native/{t}.log' for t in ('native','pipeline')]
FILES += [f'evidence/integer/{f}' for f in ('evaluation.csv','cascade_predictions.json','detector_layer_parity.json',
          'identity_layer_parity.json','resource_budget.json','environment.json','data_scope.json')]
EXTRA={'models/deploy/exp7_int8_v1/deployment.json':'evidence/integer/deployment_reference.json',
       'models/deploy/exp7_int8_v1/board_vectors/manifest.json':'evidence/integer/board_vectors_manifest.json'}

def main():
    c=paramiko.SSHClient();c.load_system_host_keys(str(Path.home()/'.ssh/known_hosts'))
    c.set_missing_host_key_policy(paramiko.RejectPolicy())
    c.connect('100.66.42.70',2222,'wangyao',key_filename=str(Path.home()/'.ssh/wangyao'),look_for_keys=False,allow_agent=False,timeout=20)
    records=[]
    try:
        with c.open_sftp() as s:
            if s.normalize(str(REMOTE))!=str(REMOTE):raise RuntimeError('canonical remote directory required')
            for remote,local in [(f,f) for f in FILES]+list(EXTRA.items()):
                p=REMOTE/remote
                if not stat.S_ISREG(s.lstat(str(p)).st_mode):raise ValueError('regular artifact only')
                with s.open(str(p),'rb') as f:data=f.read()
                dest=ROOT/local;dest.parent.mkdir(parents=True,exist_ok=True)
                if dest.exists() and dest.read_bytes()!=data:
                    old=dest.read_bytes();backup=ROOT/'evidence/history/artifacts'/hashlib.sha256(old).hexdigest()/dest.name
                    backup.parent.mkdir(parents=True,exist_ok=True)
                    if not backup.exists():backup.write_bytes(old)
                dest.write_bytes(data)
                records.append({'remote':str(p),'local':str(dest),'sha256':hashlib.sha256(data).hexdigest()})
        (ROOT/'evidence/compiled_artifact_transfers_final.json').write_text(json.dumps(records,indent=2)+'\n')
        print('Fetched OUR firmware/reports:',len(records),'; no models/photos downloaded')
    finally:c.close()
if __name__=='__main__':main()
