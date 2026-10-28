"""Reuse frozen production RTL, run real RV32 GPIO/CNN and inspect raw DDR embedding."""
from pathlib import Path
import hashlib
import json
import os
import struct
import subprocess
import time

R=Path(__file__).resolve().parents[1]
BASE=R/'tests/production_joint_L07_r2'
OUT=R/'update/evidence/raw_joint'

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    previous=json.loads((BASE/'summary.json').read_text())
    assert previous['passed']
    for name,digest in previous['source_sha256'].items():
        assert sha(R/name)==digest, 'Production r2 input drift: '+name
    model=R/'ai_model/model.bfb'
    b=model.read_bytes();h=struct.unpack_from('<32I',b)
    assert h[1]==5
    n=struct.unpack_from('<16I',b,h[5]);assert n[7]==1
    t=struct.unpack_from('<4Ii3I',b,h[5]+n[9]+32*n[4])
    assert t[1:4]==(1,1,128) and t[5:]==(0,0,0), 'Output shape/layout changed'
    # Tensor ABI has offset,H,W,C,scale,reserved[3]; HWC tightly packed.
    # The current 1x1x128 output is contiguous without row/channel gaps.
    assert t[0]+128<=n[8]
    relative=0x1000000+t[0]
    expected=R/'update/evidence/wire_registered_ai_test_center_expected_output128.bin'
    assert expected.stat().st_size==128
    firmware=BASE/'firmware.hex'
    assert sha(firmware)==sha(R/'ai_model/build/firmware.hex')
    assert (BASE/'frame.rgb').read_bytes()==__import__('numpy').load(R/'ai_model/wire_registered_ai_test_center.npy').tobytes()
    cpp=R/'update/l07_raw_joint.cpp';exe=OUT/'simulation.exe'
    command=previous['commands'][1].copy()
    oldcpp=str(R/'tests/hardware/l06_production_joint.cpp')
    assert command.count(oldcpp)==1
    command[command.index(oldcpp)]=str(cpp)
    command[-1]=str(exe)
    objfiles=sorted(p for p in (BASE/'obj').iterdir() if p.is_file())
    inputs=[Path(__file__),cpp,model,firmware,expected,BASE/'frame.rgb',BASE/'expected.packet',BASE/'l06_joint_top.v',R/'update/evidence/identity_validation.json',*objfiles]
    hashes={str(p.relative_to(R)):sha(p) for p in inputs}
    identity=json.loads((R/'update/evidence/identity_validation.json').read_text())
    assert identity['status']=='PASS'
    case=next(c for c in identity['cases'] if c['name']=='wire_registered_ai_test_center')
    assert hashlib.sha256(expected.read_bytes()).hexdigest()==case['output_int8_sha256']
    env=dict(os.environ)
    env['PATH']='C:/Windows/System32;C:/Windows'
    commands=[command,[str(exe),str(model),str(BASE/'frame.rgb'),str(BASE/'expected.packet'),str(OUT/'result.json'),str(expected),hex(relative)]]
    manifest={'scope':'Actual RV32 main + real CNN + GPIO, behavioral DDR raw INT8 check','inputs_sha256':hashes,'production_r2_source_sha256':previous['source_sha256'],'output_tensor':{'net_offset':h[5],'index':n[4],'arena_offset':t[0],'shape':list(t[1:4]),'reserved':list(t[5:]),'strides_hwc':[128,128,1],'ddr_relative_offset':relative},'commands':commands}
    (OUT/'input_manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    started=time.monotonic()
    for cmd,log in zip(commands,('compile.log','run.log')):
        print('RUN',log,flush=True)
        with (OUT/log).open('w') as handle:
            subprocess.run(cmd,stdout=handle,stderr=subprocess.STDOUT,env=env,check=True,timeout=1200)
    assert hashes=={str(p.relative_to(R)):sha(p) for p in inputs}, 'Input drift during simulation'
    result=json.loads((OUT/'result.json').read_text())
    assert result['passed'] and result['raw128_pass']
    actual=bytes.fromhex(result['raw128_hex'])
    assert actual==expected.read_bytes()
    result.update(manifest)
    result.update({'status':'PASS','wall_seconds':round(time.monotonic()-started,3),'actual128_sha256':hashlib.sha256(actual).hexdigest(),'executable_sha256':sha(exe),'limitations':['Behavioral DDR line memory; physical DDR controller and board not tested.','Flash intentionally absent; actual firmware host COMMIT verifies preloaded DDR model.','Enrollment-overlap fixture is numerical consistency evidence, not accuracy evidence.']})
    (OUT/'summary.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({'status':'PASS','raw128_sha256':result['actual128_sha256'],'relative_offset':relative,'cnn_starts':result['cnn_starts'],'wall_seconds':result['wall_seconds']},indent=2),flush=True)

if __name__=='__main__':main()
