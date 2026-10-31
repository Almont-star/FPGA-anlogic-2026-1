"""Read-only empty-scene phase, with explicit deployment and complete raw audit."""
from pathlib import Path
from datetime import datetime, timezone, timedelta
import argparse
import hashlib
import json
import struct
import sys
import time

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'host'))
import performance
import network_performance
from model_flash import Client,PacedSerial,WinSerial


def now():return datetime.now(timezone(timedelta(hours=8))).isoformat()
def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()


class ReadOnly(Client):
    def transact(self,cmd,data=b'',timeout=45):
        if cmd not in (1,0x0B,0x0C) or data:raise ValueError('Read-only status/performance requests only')
        return super().transact(cmd,data,timeout)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--phase',required=True);p.add_argument('--kind',choices=('L09','L11'),required=True)
    p.add_argument('--receipt',type=Path,required=True);p.add_argument('--port',default='COM14')
    a=p.parse_args();out=ROOT/'field_reports'/a.phase;out.mkdir(exist_ok=False)
    receipt=json.loads(a.receipt.read_text(encoding='utf-8'))
    expected={'L09':'d12c00ca866a50ad7218829870973848f3109370790f863fb09772a8eb97f728',
              'L11':'001c36aed86336521984f7165b616a1e2d17864fe6779e73ab554fc6c41e173a'}[a.kind]
    assert receipt['download_status']=='PASS' and receipt['sha256']==expected
    assert sha(receipt['bit'])==expected
    report={'phase':a.phase,'kind':a.kind,'started_at':now(),'scene':'user-confirmed currently unoccupied',
            'camera_position_lighting_fixed_requested':True,'scene_video_recorded':False,
            'bit_sha256':expected,'download_receipt_sha256':sha(a.receipt),'port':a.port,'baud':921600,
            'flash_written':False,'reset_command_sent':False,'physical_end_to_end_qualified':False,
            'video_UPD_measured':False,'video_version':'NOT_VERIFIED_AFTER_POWER_EVENT',
            'video_reprogrammed':False,'script_sha256':sha(Path(__file__))}
    serial=None;records=[];extended=[];roles={};previous=None;seen={};errors=[];warm=0
    clock=time.monotonic()
    try:
        with (out/'raw.jsonl').open('x',encoding='utf-8') as stream:
            serial=PacedSerial(WinSerial(a.port));client=ReadOnly(serial)
            raw=client.transact(1);report['status_raw_hex']=raw.hex()
            status=struct.unpack('<8I',raw)
            model=(ROOT/'ai_model/model.bfb').read_bytes()
            assert status[2]==1 and status[4]==len(model) and status[5]==struct.unpack_from('<I',model,12)[0] and status[6]==50000000
            report['model_ready_size_header_crc_match']=True
            while len(records)<30:
                if time.monotonic()-clock>600:raise TimeoutError('Phase incomplete; raw retained')
                item={'phase':a.phase,'software':a.kind,'command':'0x0C' if a.kind=='L11' else '0x0B','request_started_at':now()}
                try:
                    raw=client.transact(0x0C if a.kind=='L11' else 0x0B)
                    item.update(raw_hex=raw.hex(),received_at=now())
                    extra=network_performance.decode(raw) if a.kind=='L11' else None
                    r=(extra['profile'] if extra is not None else None) if a.kind=='L11' else performance.decode(raw)
                    if r is None:
                        item['sample_role']='empty'
                        if previous is not None:raise ValueError('Empty after completed record; suspected reset')
                    else:
                        key=(r['generation'],r['frame_id']);body=item['raw_hex']
                        if key in seen:
                            assert seen[key]==body and key==previous,'Reused key or changed completed record'
                            item['sample_role']='duplicate'
                        else:
                            if previous:
                                assert key[0]==previous[0]+1 and key[1]>previous[1],'Generation gap/reset or out-of-order FID'
                            seen[key]=body;previous=key
                            assert r['fused'] and not r['fault'] and r['state']==0,'Unexpected path/fault/state in empty scene'
                            if warm<5:warm+=1;item['sample_role']='warmup'
                            else:
                                records.append(r)
                                if extra:extended.append(extra)
                                item['sample_role']='sample'
                                print(f'{a.phase} {len(records)}/30 frame={r["frame_id"]} AI_ms={r["cycles"]["ai_total"]/50000:.3f}',flush=True)
                    role=item.get('sample_role','invalid');roles[role]=roles.get(role,0)+1
                except Exception as exc:
                    item['error']={'type':type(exc).__name__,'message':str(exc)};raise
                finally:
                    stream.write(json.dumps(item)+'\n');stream.flush()
                time.sleep(.2)
            report['complete']=True
    except Exception as exc:
        report['complete']=False;errors.append({'type':type(exc).__name__,'message':str(exc)})
    finally:
        if serial:serial.close()
        report.update(ended_at=now(),elapsed_seconds=time.monotonic()-clock,roles=roles,errors=errors)
        if records:report['summary']=performance.summary(records)
        if extended:report['network_summary']=network_performance.summaries(extended)
        report['raw_sha256']=sha(out/'raw.jsonl') if (out/'raw.jsonl').exists() else None
        (out/'report.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({'phase':a.phase,'complete':report['complete'],'samples':len(records),'errors':errors}),flush=True)
    return 0 if report['complete'] else 1


if __name__=='__main__':raise SystemExit(main())
