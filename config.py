"""Shared settings and paths. Machine-specific paths go in paths.local.yaml (not committed)."""
import os, yaml
ROOT = os.path.dirname(os.path.abspath(__file__))
_local = os.path.join(ROOT, 'paths.local.yaml')
_paths = yaml.safe_load(open(_local)) if os.path.exists(_local) else {}
def path(key, default):
    p = _paths.get(key, default)
    return p if os.path.isabs(p) else os.path.join(ROOT, p)
DATA_RAW = path('raw', 'data/raw')
MTF_12_DIR = path('mtf_12', 'data/manual/us_mtf/12th')
MTF_810_DIR = path('mtf_810', 'data/manual/us_mtf/8th_10th')
PROCESSED = os.path.join(ROOT, 'data', 'processed')
OUTPUTS = os.path.join(ROOT, 'outputs')
