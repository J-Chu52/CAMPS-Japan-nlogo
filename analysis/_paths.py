"""Common paths for the v4.4 analysis scripts. All paths are relative to the repository root."""
import os
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EMP = os.path.join(REPO, 'data', 'empirical')
VAL = os.path.join(REPO, 'data', 'validation')
OUT = os.environ.get('CAMPS_OUT', os.path.join(REPO, 'outputs', 'v4.4'))
os.makedirs(OUT, exist_ok=True)
THEORY_DIR = os.path.join(VAL, 'theory_pure')
OAT_DIR = os.path.join(VAL, 'sensitivity_oat', 'oat')
FAC_DIR = os.path.join(VAL, 'factorial_v4.4', 'fac')
