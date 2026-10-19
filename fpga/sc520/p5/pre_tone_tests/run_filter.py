from pathlib import Path
from collections import deque
import hashlib
import json
import subprocess
import argparse
import numpy as np

here=Path(__file__).resolve().parent
case=here.parent
rtl=case/'color_tone/fpga/rtl/app/sc520_rgb_denoise_4.v'
tb=here/'tb_filter.v'
model=case/'test_fixtures/audit/models/ph1p_logic_eram_behavior.v'
seed=52020261013
rng=np.random.default_rng(seed)
parser=argparse.ArgumentParser()
parser.add_argument('--tag',default='r2')
tag=parser.parse_args().tag
assert tag.replace('_','').isalnum()

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def oracle(image,bypass):
    image=image.astype(np.int32)
    result=image.copy()
    if bypass:return result.astype(np.uint8)
    anchor=image[2:,2:]
    total=np.zeros_like(anchor)
    for dy in (-2,-1,0):
        for dx in (-2,-1,0):
            if (dy,dx)==(0,0):continue
            neighbor=image[2+dy:image.shape[0]+dy,2+dx:image.shape[1]+dx]
            accept=np.max(np.abs(neighbor-anchor),axis=2)<=16
            total+=np.where(accept[:,:,None],neighbor,anchor)
    result[2:,2:]=(total+4)//8
    return result.astype(np.uint8)

def pack(pixels):
    value=0
    for lane,(r,g,b) in enumerate(pixels):value|=(int(r)*65536+int(g)*256+int(b))<<(24*lane)
    return value

def run(name,w,h,frames,metrics=None):
    out=here/(name+'_'+tag)
    out.mkdir(exist_ok=False)
    history=deque([0,0,0])
    clocks=0
    pixels=0
    def cycle(stream,dat=0,v=0,u=0,l=0,b=0,r=1,gold=0):
        nonlocal clocks
        if not r:history.clear();history.extend([0,0,0]);expected=0
        else:
            expected=history.popleft()
            history.append(gold|(v<<96)|(u<<97)|(l<<98))
        vec=dat|(v<<96)|(u<<97)|(l<<98)|(b<<99)|(r<<100)|(expected<<101)
        stream.write(f'{vec:050x}\n')
        clocks+=1
    with (out/'vectors.hex').open('w') as f:
        for _ in range(3):cycle(f,r=0)
        for index,(image,bypass,standalone,reset_middle) in enumerate(frames):
            expected=oracle(image,bypass)
            if standalone:cycle(f,u=1,b=int(bypass))
            stop=h//2 if reset_middle else h
            for y in range(stop):
                for x in range(0,w,4):
                    # Toggle control in the middle: it must remain frame-frozen.
                    control=int(bypass) if y<h//3 else int(not bypass)
                    first=(x==0 and y==0)
                    if first:control=int(bypass)
                    cycle(f,pack(image[y,x:x+4]),1,int(first and not standalone),int(x==w-4),control,
                          gold=pack(expected[y,x:x+4]))
                    pixels+=4
                    if (x//4+3*y+index)%29==7:
                        cycle(f,dat=(1<<96)-1,b=control)
                if y%7==3:cycle(f,b=int(not bypass))
            if reset_middle:
                # Reset cancels all in-flight pixels and leaves stale RAM.
                cycle(f,r=0)
                cycle(f,r=0)
            for _ in range(5):cycle(f,b=int(not bypass))
        for _ in range(5):cycle(f)
    commands=[
        [r'C:\iverilog\bin\iverilog.exe','-g2012','-Wall','-s','tb_filter',f'-DW={w}',f'-DH={h}','-o','sim.vvp',str(rtl),str(tb),str(model)],
        [r'C:\iverilog\bin\vvp.exe','sim.vvp']]
    for command,log in zip(commands,['compile.log','run.log']):
        with (out/log).open('w') as f:subprocess.run(command,cwd=out,stdout=f,stderr=subprocess.STDOUT,check=True,timeout=300)
    assert 'FILTER PASS' in (out/'run.log').read_text()
    return dict(name=name,width=w,height=h,frames=len(frames),valid_pixels=pixels,clocks=clocks,metrics=metrics,
                files={p.relative_to(here).as_posix():sha(p) for p in out.iterdir() if p.suffix in ('.hex','.log')})

manifest={str(p.relative_to(case)):sha(p) for p in [rtl,tb,model,Path(__file__)]}
small=[]
for color in [(0,0,0),(255,255,255),(1,128,254),(254,1,128),(30,90,50)]:
    small.append((np.tile(np.array(color,dtype=np.uint8),(12,20,1)),False,len(small)%2==0,False))
edge=np.zeros((12,20,3),dtype=np.uint8)
edge[:]=[40,40,40]
edge[:,10:]=[210,210,210]
edge[3:9,5]=[255,255,255]
edge[5,2:17]=[255,255,255]
edge[9:,12:]=[230,40,20]
assert np.array_equal(oracle(edge,False),edge),'high contrast lines/edges must remain exact'
small.append((edge,False,True,False))
for i in range(5):
    im=rng.integers(0,256,(12,20,3),dtype=np.uint8)
    small.append((im,i%2==1,i%3==0,i==2))
smooth=np.clip(np.indices((12,20)).sum(axis=0)[:,:,None]+np.array([30,35,40]),0,255).astype(np.uint8)
small.append((smooth,False,False,False))
results=[run('small',20,12,small)]
native=[]
measure=[]
for i in range(2):
    clean=np.tile(np.array([60,80,50],dtype=np.int32),(720,1280,1))
    noisy=(clean+rng.integers(-8,9,clean.shape)).astype(np.uint8)
    filt=oracle(noisy,False).astype(np.int32)
    crop=(slice(4,-4),slice(4,-4))
    before=noisy.astype(np.int32)[crop]-clean[crop]
    after=filt[crop]-clean[crop]
    metrics=dict(input_rms=np.sqrt(np.mean(before**2,axis=(0,1))).tolist(),
                 output_rms=np.sqrt(np.mean(after**2,axis=(0,1))).tolist(),
                 mean_bias=np.mean(after,axis=(0,1)).tolist())
    assert max(metrics['output_rms'])<2 and max(abs(v) for v in metrics['mean_bias'])<.1
    measure.append(metrics)
    native.append((noisy,False,i==0,False))
results.append(run('native',1280,720,native,measure))
assert all(sha(case/p)==h for p,h in manifest.items())
record=dict(result='PASS',seed=seed,sources=manifest,tests=results,
            high_contrast_edges_and_single_pixel_lines='bit-exact',
            scope='Independent spatial array oracle, 3-clock pipeline and per-clock flags; synthetic noise, not measured board SNR',
            limitations=['Causal neighborhoods can soften low-contrast texture.','Large isolated outliers outside RANGE may remain.'])
(here/'result.json').write_text(json.dumps(record,indent=2),encoding='utf-8')
print(json.dumps(record,indent=2))
