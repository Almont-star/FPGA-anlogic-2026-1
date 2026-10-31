"""Read saved real-board evidence only. No hardware access or inference."""
from pathlib import Path
import csv,datetime,hashlib,json,re,statistics
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'evidence/validation/r17_board_parity_20261024'
DEBUG=ROOT/'evidence/board_debug/r17_parity_20261024'
BIT=ROOT/'build/td/b_board_r17_identity_parity_v1_20261024/phy_1/camera_to_dsi_display.bit'
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    assert not (OUT/'board_acceptance.json').exists(),'Immutable evidence: use a new revision/tag'
    logs=[DEBUG/'r17_first_golden.log',*[DEBUG/f'r17_repeat_golden_{i}.log' for i in range(1,4)]]
    paths=[];rows=[]
    for k,log in enumerate(logs):
        match=re.search(r'THIS RUN OUTPUT: (.+)',log.read_text(encoding='utf-8-sig'));assert match,log
        p=Path(match[1].strip());paths.append(p)
        parity=read(p/'golden_parity.json');assert parity['completed'] and parity['passed'] and len(parity['cases'])==parity['expected']==9
        assert all(c['passed'] and not c['different_words'] for c in parity['cases'])
        assert not (p/'fatal_error.json').exists()
        assert read(p/'selftest.json')['status']=='PASSED'
        found=0
        for file in p.glob('*.json'):
            d=read(file)
            if 'file' not in d:continue
            assert d['post_run_health_words'][1]&3==1 and d['post_run_health_words'][2]
            assert d['model_crc32']==2114621610 and d['error_code']==0
            assert d['backend']=='FPGA_RTL_CNN_WITH_RV32_CONTROL'
            rows.append(dict(round=k+1,file=Path(d['file']).name,state=d['state'],identity=d['identity'],warning_required=d['warning_required'],
                inference_seconds=d['inference_seconds_cycles'],image_upload_seconds=d['image_upload_seconds'],image_commit_seconds=d['image_commit_seconds'],
                run_roundtrip_seconds=d['roundtrip_seconds'],transfer_commit_run_seconds=d['total_image_seconds'],
                cnn_read_lines=d['cnn_read_lines_delta'],cnn_write_lines=d['cnn_write_lines_delta'],numerical_parity=True));found+=1
        assert found==9
    q=read(DEBUG/'r17_quant_probe/summary.json');assert q['passed'] and q['channels']==192
    pre=read(DEBUG/'r17_prefix_full/summary.json');assert [x['op'] for x in pre['records']]==[1,2]
    assert all(x['sampled']==x['total']==200704 and x['different_bytes']==0 for x in pre['records'])
    assert read(DEBUG/'r17_recovery/summary.json')['passed']
    clean=(DEBUG/'load_r17_retry_spd3.log').read_text();assert 'Chip validation success: PH1P35MDG324' in clean and not re.search(r'ERROR:|CRITICAL-WARNING:',clean)
    normal=[x for x in rows if x['state']!='quality_insufficient'];reject=[x for x in rows if x['state']=='quality_insufficient']
    def bounds(xs,key):return dict(min=min(x[key] for x in xs),max=max(x[key] for x in xs),mean=statistics.mean(x[key] for x in xs))
    report=dict(status='ACTUAL_B_BOARD_NUMERICAL_PARITY_PASS_NOT_CAMERA_ACCURACY',completed_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),
        port='COM6',bit=str(BIT),bit_sha256=sha(BIT),model_sha256=sha(ROOT/'models/deploy/r15_fixed_demo_v1/model.bfb'),
        rounds=4,cases_per_round=9,passed_runs=len(rows),normal_runs=len(normal),exposure_reject_runs=len(reject),
        result_directories=[str(p) for p in paths],quant_probe_channels=192,prefix_compared_bytes=401408,
        crc_rejection_recovery=True,clean_sram_download_log=str(DEBUG/'load_r17_retry_spd3.log'),
        first_download_transport_error_log_retained=str(DEBUG/'load_r17.log'),
        timing=dict(normal_run_seconds=bounds(normal,'inference_seconds'),exposure_reject_seconds=bounds(reject,'inference_seconds'),
            normal_image_upload_seconds=bounds(normal,'image_upload_seconds'),normal_transfer_commit_run_seconds=bounds(normal,'transfer_commit_run_seconds')),
        limitations=['Fixed ROI identity only; NO face detector/keypoints/alignment',
            'Golden contains enrollment photos; no independent camera accuracy/false-accept rate',
            'No physical KEY3/power-cycle/long-duration/reliability/security certification test',
            'No Flash write, no A-board changes, no server training, no host neural fallback'])
    with (OUT/'board_results.csv').open('w',newline='',encoding='utf-8-sig') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
    (OUT/'board_acceptance.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(report,ensure_ascii=False,indent=2))
if __name__=='__main__':main()
