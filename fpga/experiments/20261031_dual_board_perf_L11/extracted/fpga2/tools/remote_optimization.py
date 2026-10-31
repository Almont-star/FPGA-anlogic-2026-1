"""Maintainer: isolated compile/test workspace; never connects to an FPGA.

Uses existing user's SSH key through Paramiko (Windows OpenSSH does not parse
this key). No secret contents are printed or copied. Server writes stay within
the explicitly authorized fpga/b_board directory. Training/data are untouched.
"""
import argparse
from pathlib import Path, PurePosixPath
import shlex
import stat
import sys

import paramiko

ROOT=Path(__file__).resolve().parents[1]
BASE=PurePosixPath('/mnt/mydrive/users/wangyao/fpga/b_board')
WORK=BASE/'optimization_r9_20261022'


def mkdir(s,p):
    try:s.mkdir(str(p))
    except OSError:
        if not stat.S_ISDIR(s.lstat(str(p)).st_mode):raise


def main():
    ap=argparse.ArgumentParser();ap.add_argument('action',choices=['upload','run','fetch'])
    ap.add_argument('--command');ap.add_argument('--files',nargs='*',default=[])
    args=ap.parse_args()
    client=paramiko.SSHClient()
    client.load_system_host_keys(str(Path.home()/'.ssh/known_hosts'))
    client.set_missing_host_key_policy(paramiko.RejectPolicy())
    client.connect('100.66.42.70',2222,'wangyao',key_filename=str(Path.home()/'.ssh/wangyao'),
                   look_for_keys=False,allow_agent=False,timeout=20)
    try:
        with client.open_sftp() as s:
            if s.normalize(str(BASE))!=str(BASE):raise ValueError('unexpected server base')
            if args.action=='upload':
                mkdir(s,WORK)
                files=[]
                if args.files:
                    for name in args.files:
                        p=(ROOT/name).resolve()
                        if ROOT not in p.parents or not p.is_file():raise ValueError('project file only')
                        files.append(p)
                else:
                    for directory in ['firmware','fpga/rtl','fpga/sim','third_party/picorv32','host','tools','tests']:
                        files.extend(p for p in (ROOT/directory).rglob('*')
                                     if p.is_file() and '__pycache__' not in p.parts)
                    for p in (ROOT/'evidence/history/pre_r9_20261022/firmware').iterdir():
                        files.append(p)
                for p in files:
                    if 'pre_r9_20261022' in p.parts:relative=PurePosixPath('baseline/firmware')/p.name
                    else:relative=PurePosixPath(p.relative_to(ROOT).as_posix())
                    remote=WORK/relative
                    for parent in reversed(remote.parents):
                        if parent==WORK or WORK in parent.parents:mkdir(s,parent)
                    # Only our newly-created workspace is ever overwritten.
                    s.put(str(p),str(remote))
                for name,target in [('.tools',BASE/'.tools'),('models',BASE/'models')]:
                    p=WORK/name
                    try:s.lstat(str(p))
                    except FileNotFoundError:s.symlink(str(target),str(p))
                print('Uploaded isolated source snapshot to',WORK,'; training/model/data untouched; existing toolchain reused')
            elif args.action=='fetch':
                for name in args.files:
                    relative=PurePosixPath(name)
                    if relative.is_absolute() or '..' in relative.parts:raise ValueError('relative artifact only')
                    remote=WORK/relative;local=ROOT/str(relative)
                    if not stat.S_ISREG(s.lstat(str(remote)).st_mode):raise ValueError('regular artifact only')
                    local.parent.mkdir(parents=True,exist_ok=True)
                    s.get(str(remote),str(local));print('Fetched',relative)
        if args.action=='run':
            if not args.command:raise ValueError('--command required')
            _,out,err=client.exec_command('cd '+shlex.quote(str(WORK))+' && '+args.command,get_pty=True)
            for line in iter(out.readline,''):sys.stdout.write(line);sys.stdout.flush()
            code=out.channel.recv_exit_status()
            if code:raise SystemExit(code)
    finally:client.close()


if __name__=='__main__':main()
