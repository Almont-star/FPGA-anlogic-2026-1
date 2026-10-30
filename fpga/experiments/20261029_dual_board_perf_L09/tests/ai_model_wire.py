"""Downsampling regression; simulated viewport framing, no accuracy claim."""
from pathlib import Path
import ctypes as C,json,sys,hashlib
import numpy as np
from PIL import Image
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'ai_model'))
from prepare_l06 import library,run,SOURCE
lib=library();bundle=(ROOT/'ai_model/model.bfb').read_bytes();cases=[]
for p in sorted((SOURCE/'board_vectors').glob('*.png')):
 rgb=np.asarray(Image.open(p).convert('RGB'));_,r,_=run(lib,bundle,rgb)
 for framing in ('center','detector_centered'):
  top=84 if framing=='center' else max(0,min(168,(int(r[6])+int(r[8]))//2-108))
  # Only this PC scenario-generation step uses Pillow. Firmware receives RGB16090.
  wire=np.asarray(Image.fromarray(rgb[top:top+216]).resize((160,90),Image.Resampling.BILINEAR));frame=np.empty((384,384,3),np.uint8);lib.l06_letterbox(wire.ctypes.data,frame.ctypes.data)
  code,words,v=run(lib,bundle,frame);name=p.stem+'_'+framing;print(name,'state',words[1],'id',words[3],'quality',words[25],flush=True)
  np.save(ROOT/'ai_model'/('wire_'+name+'.npy'),wire)
  cases.append({'name':name,'crop_ltrb':[0,top,384,top+216],'preparation':'16:9 crop of archive384fixture, Pillow bilinear to16090, exact firmware integer384letterbox','code':code,'words':words,'embedding':v if code==0 else None,'wire_sha256':hashlib.sha256(wire.tobytes()).hexdigest()})
(ROOT/'tests/ai_model_wire.json').write_text(json.dumps({'scope':'framing/downsample regression; enrollment overlap, not camera or accuracy proof','model_sha256':hashlib.sha256(bundle).hexdigest(),'cases':cases},indent=2)+'\n')
