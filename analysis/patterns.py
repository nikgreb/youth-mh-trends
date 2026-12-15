"""DRAFT pattern labels (the five possibilities in the Anglosphere doc). Thresholds await Nik's review.

For each source x outcome x sex x age group, with "worse" meaning higher (or lower for better_when_higher outcomes):
  margin = 3% of the value (relative), set in MARGIN.
  peak   = worst value from 2020 onward (the COVID-era peak), compared with the last year.
  1. beyond COVID recovery : last year better than 2019 by more than the margin
  2. full COVID recovery   : last year within the margin of 2019
  3. partial COVID recovery: last year worse than 2019 by more than the margin, and better than the peak by more than the margin
  4. plateauing            : not better than the peak, and within the margin of the previous survey wave
  5. worsening             : not better than the peak, and worse than the previous survey wave by more than the margin
Usage: python analysis/patterns.py us_mtf
"""
import os, sys
import pandas as pd, yaml
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import config

MARGIN = 0.03
PRE_COVID_YEAR = 2019
PEAK_FROM = 2020

def label(s, worse=1, margin=MARGIN):
    s = s.dropna().sort_index(); last_y = s.index[-1]; last = s.iloc[-1]
    rel = lambda a, b: (a - b) / b * worse            # >0 means a is worse than b
    pk = s.loc[PEAK_FROM:]; peak = pk.max() if worse > 0 else pk.min()
    v19 = s[PRE_COVID_YEAR]
    if rel(last, v19) < -margin: return 'beyond COVID recovery'
    if abs(rel(last, v19)) <= margin: return 'full COVID recovery'
    if rel(last, peak) < -margin: return 'partial COVID recovery'
    prev = s.iloc[-2]
    return 'plateauing' if rel(last, prev) <= margin else 'worsening'

def run(source):
    d = pd.read_csv(os.path.join(config.PROCESSED, f'{source}.csv'))
    better = {k for k, v in yaml.safe_load(open(os.path.join(config.ROOT, 'catalog', 'outcomes.yaml'))).items() if v.get('better_when_higher')}
    rows = []
    for (oid, sx, ag), g in d.groupby(['outcome_id', 'sex', 'age_group']):
        s = g.set_index('year').value
        if PRE_COVID_YEAR not in s or s.index.max() <= PEAK_FROM: continue
        rows.append(dict(source_id=source, outcome_id=oid, sex=sx, age_group=ag, last_year=int(s.index.max()),
                         pattern=label(s, -1 if oid in better else 1)))
    return pd.DataFrame(rows)

if __name__ == '__main__':
    t = run(sys.argv[1]); os.makedirs(os.path.join(config.OUTPUTS, sys.argv[1]), exist_ok=True)
    t.to_csv(os.path.join(config.OUTPUTS, sys.argv[1], 'patterns_DRAFT.csv'), index=False); print(t.to_string(index=False))
