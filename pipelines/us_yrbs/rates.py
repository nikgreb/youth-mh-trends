"""YRBS (US, national high school): weighted % by sex and year, 1991-2025.

Input: CDC's combined national file data/raw/us_yrbs/sadc_2025_national.dat (see MANIFEST.md),
column positions from CDC's 2025-SADC-SAS-Input-Program.sas.
Output: data/processed/us_yrbs.csv (shared layout).
Check: 2025 by sex matches CDC's 2025 YRBS summary Table 47 to the integer.
"""
import os, sys
import pandas as pd
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
import config

COLS = {'year': (114, 121), 'weight': (125, 134), 'sex': (162, 164),
        'qn26': (381, 383), 'qn27': (384, 386), 'qn28': (387, 389), 'qn29': (390, 392)}   # 1-based, inclusive
OUTCOMES = {'qn26': ('persistent_sadness', 'L2'), 'qn27': ('suicidal_ideation', 'L2'),
            'qn28': ('suicide_plan', 'L2'), 'qn29': ('suicide_attempt', 'L2')}

def build(src):
    df = pd.read_fwf(src, colspecs=[(a - 1, b) for a, b in COLS.values()], names=list(COLS), na_values=['.'])
    df = df.dropna(subset=['sex', 'weight'])
    rows = []
    for (y, s), g in df.groupby(['year', 'sex']):
        for q, (oid, lvl) in OUTCOMES.items():
            v = g.dropna(subset=[q])
            if len(v) == 0:
                continue
            rows.append(dict(country='USA', source_id='us_yrbs', outcome_id=oid, level=lvl, sex={1: 'F', 2: 'M'}[int(s)],
                             age_group='grades_9_12', year=int(y), value=round(100 * v.loc[v[q] == 1, 'weight'].sum() / v['weight'].sum(), 6),
                             unit='pct', ci_low=None, ci_high=None, n=len(v), break_flag=0, notes=''))
    return pd.DataFrame(rows)

if __name__ == '__main__':
    src = sys.argv[1] if len(sys.argv) > 1 else os.path.join(config.DATA_RAW, 'us_yrbs', 'sadc_2025_national.dat')
    t = build(src)
    t.to_csv(os.path.join(config.PROCESSED, 'us_yrbs.csv'), index=False)
    print('wrote', len(t), 'rows')
