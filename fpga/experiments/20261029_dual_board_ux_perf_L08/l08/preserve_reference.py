from pathlib import Path
import shutil
R=Path.cwd();B=R.parent/'20261028_dual_board_model_L07';d=Path('extracted/fpga2/models/deploy/exp7_int8_v1/board_vectors');shutil.copytree(B/d,R/d,dirs_exist_ok=True)
shutil.copytree(R/'ai_model/build',R/'ai_model/build_reference',dirs_exist_ok=True)
