"""Portable L07 build/verification launcher; no serial/JTAG or packaging commands.

Tool paths are explicit CLI parameters. Legacy scripts are executed from their
original location; only tool-path constants are replaced in memory. Production
source and constraints are never rewritten by this launcher.
"""
from pathlib import Path
import argparse
import ast
import datetime
import hashlib
import json
import os
import subprocess
import sys

R = Path(__file__).resolve().parents[1]

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('stage', choices=['model','firmware','native','identity','wire','root-checks','hardware','joint','timeout','flash','ai','attest','video-apps','qualify'])
    ap.add_argument('--zig',type=Path)
    ap.add_argument('--gcc',type=Path)
    ap.add_argument('--verilator-root',type=Path,help='Distribution containing bin/verilator_bin.exe and share/verilator/include')
    ap.add_argument('--icarus-bin',type=Path)
    ap.add_argument('--td-home',type=Path,help='TD installation/distribution root containing bin/td_commands_prompt.exe')
    ap.add_argument('--tag',help='Fresh immutable output tag for rebuilding; qualification accepts only the frozen release tag.')
    ap.add_argument('--rtl-dir',type=Path,help='Production joint directory reused by flash; default tests/production_joint_L07_r2')
    ap.add_argument('--dry-run',action='store_true')
    a=ap.parse_args()
    overrides={}
    def tool(name,needed):
        value=getattr(a,name)
        if needed:
            if value is None: ap.error('--'+name.replace('_','-')+' is required for '+a.stage)
            value=value.resolve()
            if not value.exists(): ap.error('Tool path does not exist: '+str(value))
        return value
    stage=a.stage
    zig=tool('zig',stage in {'firmware','joint','timeout','flash'})
    gcc=tool('gcc',stage in {'native','identity','root-checks'})
    vt=tool('verilator_root',stage in {'joint','timeout','flash'})
    iv=tool('icarus_bin',stage in {'hardware','video-apps'})
    td=tool('td_home',stage in {'ai','video-apps'})
    if vt:
        assert (vt/'bin/verilator_bin.exe').is_file() and (vt/'share/verilator/include/verilated.cpp').is_file(), 'Wrong Verilator distribution root'
        overrides.update(VT=vt,VH=vt/'share/verilator/include')
    if zig: overrides['ZIG']=zig
    if iv:
        assert (iv/'iverilog.exe').is_file() and (iv/'vvp.exe').is_file(), 'Wrong Icarus bin directory'
        overrides.update(IV=iv/'iverilog.exe',VVP=iv/'vvp.exe')
    if td: assert (td/'bin/td_commands_prompt.exe').is_file(), 'TD root must contain bin/td_commands_prompt.exe; do not pass an unrelated tools parent'
    scripts={
        'model':'update/prepare_model.py','firmware':'ai_model/build_firmware.py','native':'ai_model/build_native.py',
        'identity':'update/validate_identity.py','wire':'update/validate_wire.py','root-checks':'scripts/run_root_checks.py',
        'hardware':'scripts/run_hardware.py','joint':'scripts/run_production_joint.py','timeout':'scripts/run_production_joint.py',
        'flash':'scripts/run_flash_boot.py','ai':'scripts/build_ai.py','attest':'scripts/attest_ai_origins.py',
        'video-apps':'video/integration/run_apps.py','qualify':'update/qualify_l07.py'}
    script=R/scripts[stage]
    args=[]
    if stage=='firmware':args=['--zig',str(zig)]
    elif stage in {'native','identity','root-checks'}:args=['--gcc',str(gcc)]
    elif stage in {'joint','timeout'}:
        args=['--tag',a.tag or ('L07_timeout_r2' if stage=='timeout' else 'L07_r2')]
        if stage=='timeout':args+=['--timeout-test']
    elif stage=='flash':args=['--tag',a.tag or 'L07_r2','--rtl-dir',str((a.rtl_dir or R/'tests/production_joint_L07_r2').resolve())]
    elif stage=='ai':args=['--tag',a.tag or 'L07_ai_r3','--firmware',str(R/'ai_model/build/firmware.hex'),'--bram-kib','32','--td-home',str(td)]
    elif stage=='attest':args=['--tag',a.tag or 'L07_ai_r3']
    elif stage=='video-apps':args=['--tag',a.tag or 'L07_r1']
    elif stage=='qualify':args=['--ai-tag','L07_ai_r3']
    record={'stage':stage,'script':script.relative_to(R).as_posix(),'script_sha256':digest(script),'launcher_sha256':digest(Path(__file__)),
            'argv':args,'tool_overrides':{k:str(v) for k,v in overrides.items()},'dry_run':a.dry_run,
            'started_utc':datetime.datetime.now(datetime.timezone.utc).isoformat()}
    print(json.dumps(record,indent=2),flush=True)
    if a.dry_run:return 0
    # Replace only top-level literal tool assignments; all source logic remains
    # the original script and reports continue to hash its real on-disk source.
    tree=ast.parse(script.read_text(encoding='utf-8-sig'),filename=str(script))
    count={}
    for node in tree.body:
        if isinstance(node,ast.Assign):
            for target in node.targets:
                if isinstance(target,ast.Name) and target.id in overrides:
                    node.value=ast.Call(func=ast.Name(id='Path',ctx=ast.Load()),args=[ast.Constant(str(overrides[target.id]))],keywords=[])
                    count[target.id]=count.get(target.id,0)+1
    # The preserved video runner passes tool roots as string literals to its
    # PowerShell child. Replace exactly these two known tool arguments in memory.
    if stage=='video-apps':
        class ToolLiterals(ast.NodeTransformer):
            def visit_Constant(self,node):
                if node.value=='C:/iverilog/bin':return ast.copy_location(ast.Constant(str(iv)),node)
                if node.value=='C:/Users/35087/Desktop/FPGA-local-tools':return ast.copy_location(ast.Constant(str(td)),node)
                return node
        tree=ToolLiterals().visit(tree)
    if stage in {'joint','timeout','flash'}:
        assert all(count.get(n)==1 for n in ('VT','VH','ZIG')), 'Legacy runner tool assignments changed; review launcher'
    if stage=='hardware':assert count.get('IV')==1 and count.get('VVP')==1
    ast.fix_missing_locations(tree)
    namespace={'__file__':str(script),'__name__':'__main__','__package__':None}
    oldargv=sys.argv;oldcwd=Path.cwd();sys.argv=[str(script),*args]
    result=0
    try:
        os.chdir(R)
        exec(compile(tree,str(script),'exec'),namespace)
    except SystemExit as e:
        result=e.code if isinstance(e.code,int) else (0 if e.code is None else 1)
    except BaseException as e:
        record['error']=str(e);result=1
        raise
    finally:
        sys.argv=oldargv;os.chdir(oldcwd)
        record['exit_code']=result
        record['finished_utc']=datetime.datetime.now(datetime.timezone.utc).isoformat()
        out=R/'update/evidence/build_invocations';out.mkdir(parents=True,exist_ok=True)
        stamp=datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%S_%fZ')
        (out/(stamp+'_'+stage+'.json')).write_text(json.dumps(record,indent=2),encoding='utf-8')
    return result

if __name__=='__main__':
    raise SystemExit(main())
