from pathlib import Path
import subprocess,sys
r=Path(__file__).resolve().parents[1]
subprocess.run([sys.executable,str(r/'scripts/generate_flash_layout.py'),'--check'],check=True)
print('PASS shared flash partition contract')
