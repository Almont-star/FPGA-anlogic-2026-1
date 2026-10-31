"""Deterministic independent integer vectors for exact requantization."""
from pathlib import Path
import random
r=random.Random(20261023);rows=[]
for i in range(2048):
 a=r.randrange(-2**31,2**31);m=r.randrange(2**31);s=r.randrange(63)
 if i<63:a=-2**31;m=2**31-1;s=i
 elif i<126:a=2**31-1;m=2**31-1;s=i-63
 elif i<160:a=(-1 if i%2 else 1)*(2*(i-126)+1);m=1;s=1
 elif i<180:a=0 if i%2 else -2**31;m=0 if i%2 else 1;s=0
 p=a*m;q=(abs(p)+(2**(s-1) if s else 0))>>s;q=-q if p<0 else q;q=max(-2**31,min(2**31-1,q))
 rows.append(f'{((a&0xffffffff)<<70)|(m<<38)|(s<<32)|(q&0xffffffff):026x}\n')
p=Path(__file__).resolve().parents[1]/'build/r13_accelerator/requant_vectors.hex';p.parent.mkdir(parents=True,exist_ok=True);p.write_text(''.join(rows),encoding='ascii')
