"""Authorized explicit-port protocol recovery test. DDR only, no JTAG/Flash.
Bad frame CRC and bad model CRC must reject RUN, not report a negative match.
Then restore the original model/frame and check full FPGA golden outputs.
"""
from pathlib import Path
import argparse,json,struct,sys,zlib
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'host'))
from protocol import Link
def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--port',required=True);ap.add_argument('--out',type=Path,required=True)
    a=ap.parse_args();a.out.mkdir(parents=True,exist_ok=False)
    pkg=ROOT/'models/deploy/r15_fixed_demo_v1';model=(pkg/'model.bfb').read_bytes()
    fixtures={x['tag']:x for x in json.loads((pkg/'board_vectors/manifest.json').read_text())['cases']}
    records=[]
    def record(label,**data):
        r=dict(test=label,**data);records.append(r);print(json.dumps(r),flush=True)
        (a.out/'events.json').write_text(json.dumps(records,indent=2)+'\n')
    import serial
    with serial.Serial(a.port,921600,timeout=.2,write_timeout=10) as p:
        link=Link(p,180)
        def info():return list(struct.unpack('<8I',link.command(1)))
        before=info();assert before[0]==3 and before[1]&3==1
        record('before',ping=before)
        raw=(pkg/'board_vectors/no_face.rgb').read_bytes();link.upload(4,raw)
        try:link.command(9,struct.pack('<I',zlib.crc32(raw)^1));raise AssertionError('Bad image CRC accepted')
        except RuntimeError as e:assert str(e)=='FPGA error 7';record('bad_image_crc_rejected',error=str(e))
        status=info();assert not status[3] and status[1]&3==1
        words=list(struct.unpack('<32I',link.command(5)));assert words[1:3]==[4,0xffffffff] and words[24]==20
        record('run_without_image_is_system_error',ping=status,words=words)
        link.command(9,struct.pack('<I',zlib.crc32(raw)))
        crc=struct.unpack_from('<I',model,12)[0];link.command(2,struct.pack('<II',12,crc^1))
        try:link.command(3,struct.pack('<I',len(model)),timeout=120);raise AssertionError('Bad model CRC accepted')
        except RuntimeError as e:assert str(e)=='FPGA error 202';record('bad_model_crc_rejected',error=str(e))
        status=info();assert not status[2] and status[1]&3==1
        words=list(struct.unpack('<32I',link.command(5)));assert words[1:3]==[4,0xffffffff] and words[24]==20
        record('run_without_model_is_system_error',ping=status,words=words)
        link.command(2,struct.pack('<II',12,crc));link.command(3,struct.pack('<I',len(model)),timeout=120)
        for tag in ('no_face','registered_wangyao'):
            raw=(pkg/'board_vectors'/(tag+'.rgb')).read_bytes();link.upload(4,raw);link.command(9,struct.pack('<I',zlib.crc32(raw)))
            words=list(struct.unpack('<32I',link.command(5)));diff=[i for i,(x,y) in enumerate(zip(words,fixtures[tag]['words'])) if i not in (21,22) and x!=y]
            record('recovered_'+tag,words=words,different_words=diff);assert not diff
        after=info();assert after[1]&3==1 and after[2] and after[5]==crc;record('after',ping=after)
    (a.out/'summary.json').write_text(json.dumps(dict(passed=True,scope='ACTUAL_BOARD_CRC_REJECTION_RECOVERY_NOT_PHYSICAL_BUTTON_OR_POWER_CYCLE',events=records),indent=2)+'\n')
if __name__=='__main__':main()
