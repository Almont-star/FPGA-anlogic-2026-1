"""Explicit OFFLINE integer validation/calibration, NOT the board host.
Requires a separate labeled session and never crops by ground-truth face location.
Does not change any model, bit, threshold or enrollment automatically.
"""
from pathlib import Path
import argparse,csv,hashlib,json,struct,subprocess,sys
ROOT=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(ROOT/'host'),str(ROOT/'tools')]
from fixed_image import prepare_fixed_image
from fixed_board_test import decode_fixed_result
from fixed_evaluation import write_fixed_evaluation
from evaluation import load_labels,metrics
from prepare_fixed_identity import run_native

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--model',type=Path,required=True);ap.add_argument('--input-dir',type=Path,required=True)
    ap.add_argument('--labels',type=Path,required=True);ap.add_argument('--out',type=Path,required=True)
    ap.add_argument('--max-fpr',type=float,default=.01,help='Requested calibration false-positive fraction; not a statistical guarantee')
    a=ap.parse_args()
    if not 0<=a.max_fpr<=1:ap.error('max-fpr must be [0,1]')
    if a.out.exists():raise FileExistsError('Use a NEW output directory')
    exe=ROOT/'build/r15_fixed_native/fixed_native.exe'
    if not exe.is_file():raise FileNotFoundError('Run prepare_fixed_identity.ps1 to build the offline integer oracle first')
    meta=json.loads(a.model.with_name('deployment.json').read_text(encoding='utf-8-sig'));data=a.model.read_bytes()
    if hashlib.sha256(data).hexdigest()!=meta['model_sha256']:raise ValueError('Metadata/model SHA mismatch')
    labels=load_labels(a.labels);enrolled={x['source_sha256'] for x in meta['gallery_sources']}
    # Reject exact enrollment leakage. Different near-duplicate video frames still
    # require the human to split collection sessions; hashes cannot prove this.
    for name in labels:
        path=(a.input_dir/name).resolve()
        if a.input_dir.resolve() not in path.parents:raise ValueError('Unsafe input path')
        if hashlib.sha256(path.read_bytes()).hexdigest() in enrolled:raise ValueError('Enrollment image leaked into calibration/test: '+name)
    a.out.mkdir(parents=True);work=a.out/'integer';work.mkdir();results={};score_rows=[]
    h=struct.unpack_from('<32I',data);gallery=[]
    for i in range(h[7]):
        off=h[6]+260*i;gallery.append((struct.unpack_from('<I',data,off)[0],struct.unpack_from('<128h',data,off+4)))
    for number,(name,truth) in enumerate(labels.items()):
        _,wire,t=prepare_fixed_image(a.input_dir/name,meta['roi_fraction']);raw=work/(str(number)+'.rgb');raw.write_bytes(wire.tobytes())
        words=run_native(exe,a.model,raw,work/(str(number)+'.words'),False);r=decode_fixed_result(struct.pack('<32I',*words));results[name]=r
        score=dict(file=name,truth_warning=int(truth['identity'] in meta['warning_identities']),quality_rejected=int(words[1]==3),top_identity=0,top_q15=-32768,margin_q15=0)
        if words[31]:
            run_native(exe,a.model,raw,work/(str(number)+'.words'),True)
            v=struct.unpack('<128h',(work/(str(number)+'.embedding')).read_bytes());scores={}
            for identity,g in gallery:
                dot=sum(x*y for x,y in zip(v,g));s=(abs(dot)//32767)*(-1 if dot<0 else 1)
                scores[identity]=max(scores.get(identity,-32768),s)
            order=sorted(scores,key=lambda i:(-scores[i],i));who=order[0]
            score.update(top_identity=who,top_q15=scores[who],margin_q15=scores[who]-scores[order[1]])
            if score['top_q15']!=struct.unpack('<i',struct.pack('<I',words[19]))[0] or score['margin_q15']!=words[20]:raise RuntimeError('Offline matching arithmetic differs')
        score_rows.append(score)
    rows=write_fixed_evaluation(results,labels,meta['identity_ids'],meta['warning_identities'],a.out,backend='OFFLINE_INTEGER_REFERENCE_NOT_BOARD')
    with (a.out/'scores.csv').open('w',newline='',encoding='utf-8-sig') as f:
        w=csv.DictWriter(f,fieldnames=list(score_rows[0]));w.writeheader();w.writerows(score_rows)
    truth=[x['truth_warning'] for x in score_rows];warnings={meta['identity_ids'][n] for n in meta['warning_identities']}
    sweep=[]
    for tq in range(round(.30*32767),round(.91*32767),round(.01*32767)):
        for dq in (0,round(.025*32767),round(.05*32767),round(.10*32767)):
            pred=[int(not x['quality_rejected'] and x['top_identity'] in warnings and x['top_q15']>=tq and x['margin_q15']>=dq) for x in score_rows]
            m,c=metrics(truth,pred,[1]);sweep.append(dict(tau=tq/32767,delta=dq/32767,**m,**{k:c['1'][k] for k in ('tp','fp','fn','tn')}))
    with (a.out/'threshold_sweep.csv').open('w',newline='',encoding='utf-8-sig') as f:
        w=csv.DictWriter(f,fieldnames=list(sweep[0]));w.writeheader();w.writerows(sweep)
    eligible=[x for x in sweep if x['recall'] is not None and x['specificity'] is not None and 1-x['specificity']<=a.max_fpr]
    best=max(eligible,key=lambda x:(x['f1'],x['recall'],x['specificity'],x['tau'])) if eligible else None
    report=dict(scope='CALIBRATION_SUGGESTION_NOT_FINAL_TEST_NOT_BOARD',current_model_metrics=rows,recommended=best,
                samples=len(truth),positive=sum(truth),negative=len(truth)-sum(truth),model_sha256=meta['model_sha256'],
                limitations=['Same-session/near-duplicate leakage not detectable by hashes','Threshold selection biases calibration metrics; use a different final-test session',
                             'Small sample/no observed false positives is NOT a proven real-world FPR'],
                next_step='Rebuild a NEW package using suggested Tau/Delta, then evaluate a separate untouched final-test session; bit does not need rebuilding')
    (a.out/'recommendation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8');print(json.dumps(report,ensure_ascii=False,indent=2))
if __name__=='__main__':main()
