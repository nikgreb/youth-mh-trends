"""Monitoring the Future (US): weighted % by measure, sex, grade and year.

Input: Nik Greb's hand-cleaned respondent files (12th grade forms 1-6, 8th/10th grade forms 1-4),
read unchanged from the folders set in paths.local.yaml.
Output: data/processed/us_mtf_rates.csv (wide working file) and data/processed/us_mtf.csv (shared layout).

Rules (agreed with Nik, Dec 2026):
- 12th grade weight ARCHIVE_WEIGHT; 8th/10th SAMPLING_WEIGHT.
- Students who skip an item are excluded from that item's denominator.
- Depression: Bentler 6 items (2 reversed), flagged when the mean is >= 3, students answering all 6 only.
  2021 8th/10th uses the real data: four items went to a random ~37% subsample, the rest count as skipped.
- "All grades" = simple mean of the grade rates.
"""
import os, sys, glob
import pandas as pd
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
import config

AG = {'Disagree': 1, 'Mostly Disagree': 2, 'Neither': 3, 'Mostly Agree': 4, 'Agree': 5}
ITEMS = ['LIFE_MEANINGLESS', 'I_ENJOY_LIFE', 'FUTURE_HOPELESS', 'I_DO_WRONG_THING', 'MY_LIFE_NT_USEFL', 'GOOD_TO_BE_ALIVE']
REV = {'I_ENJOY_LIFE', 'GOOD_TO_BE_ALIVE'}
F12 = {i: os.path.join(config.MTF_12_DIR, f'12thGrade_Form{i}_Cleaned.csv') for i in range(1, 7)}
F810 = {i: os.path.join(config.MTF_810_DIR, f'8th_10thGrade_Form{i}_Cleaned.csv') for i in range(1, 5)}

def load(f, cols):
    h = pd.read_csv(f, nrows=0).columns
    d = pd.read_csv(f, usecols=['YEAR_OF_ADMIN', "R'S_SEX"] + [c for c in h if 'WEIGHT' in c or c == 'GRADE'] + [c for c in cols if c in h], low_memory=False)
    d['year'] = pd.to_numeric(d.YEAR_OF_ADMIN, errors='coerce')
    d.loc[d.year < 100, 'year'] += 1900          # some 12th grade files code 1976 as 76
    d['w'] = d[[c for c in d.columns if 'WEIGHT' in c][0]]
    d['grade'] = d['GRADE'] if 'GRADE' in d else '12th'
    d['sex'] = d["R'S_SEX"].map({'Female': 'Girls', 'Male': 'Boys'})
    return d

def agree(col):
    return lambda d: d[col].map(AG).pipe(lambda s: (s >= 4).astype(float).where(s.notna()))

def depression(d):
    m = pd.DataFrame({c: (6 - d[c].map(AG) if c in REV else d[c].map(AG)) for c in ITEMS})
    return (m.mean(axis=1) >= 3).astype(float).where(m.notna().sum(axis=1) == 6)

def sleep(d):
    return d['OFTN_7HRS_SLEEP'].map({'Every Day': 0, 'Nearly Every Day': 0, 'Most Days': 0, 'Sometimes': 1, 'Seldom': 1, 'Never': 1})

def think(d):
    asked = d['#DA DFCT THINK'].notna().groupby(d.year).transform('any')   # only years the item was asked
    c = d['#DA DFCT THINK'].fillna('None')                                   # cleaned files blank out "None"
    return c.isin(['10-19 Days', '20+ Days']).astype(float).where((c != 'Missing') & asked)

# outcome_id: (label, items, forms {12: [...], 810: [...]}, function, definition)
SPEC = {
 'depressive_symptoms': ('Depressive symptoms', ITEMS, {12: [6], 810: [2]}, depression, 'Mean of 6 Bentler items at 3.0+, among students answering all 6'),
 'short_sleep': ('Sleep less than 7 hours', ['OFTN_7HRS_SLEEP'], {12: [2], 810: [2]}, sleep, 'Gets 7+ hours sleep only sometimes, seldom or never'),
 'self_satisfaction': ('Satisfied with themselves', ['SATISFD_W_MYSELF'], {12: [5], 810: [2]}, agree('SATISFD_W_MYSELF'), 'Agree or mostly agree'),
 'loneliness': ('Loneliness', ['OFTN_FEEL_LONELY'], {12: [5], 810: [3]}, agree('OFTN_FEEL_LONELY'), '"A lot of times I feel lonely": agree or mostly agree'),
 'meaninglessness': ('Meaninglessness', ['LIFE_MEANINGLESS'], {12: [6], 810: [2]}, agree('LIFE_MEANINGLESS'), '"Life often seems meaningless": agree or mostly agree'),
 'uselessness': ('Uselessness', ['MY_LIFE_NT_USEFL'], {12: [5], 810: [2]}, agree('MY_LIFE_NT_USEFL'), '"My life is not very useful": agree or mostly agree'),
 'no_chance_success': ('Not much chance at successful life', ['PPL_LK_ME_-CHANC'], {12: [5], 810: []}, agree('PPL_LK_ME_-CHANC'), 'Agree or mostly agree (12th grade only)'),
 'enjoy_risk': ('Enjoy risk taking', ['LIKE_RISK_SOME_X'], {12: [2], 810: [2]}, agree('LIKE_RISK_SOME_X'), '"I like to take risks sometimes": agree or mostly agree'),
 'difficulty_concentrating': ('Difficulty thinking or concentrating', ['#DA DFCT THINK'], {12: [1], 810: []}, think, '10+ days in past 30 (12th grade only)'),
}

def build():
    out = []
    for oid, (label, cols, forms, fn, defn) in SPEC.items():
        parts = []
        for g, fl in forms.items():
            for i in fl:
                d = load((F12 if g == 12 else F810)[i], cols); d['y'] = fn(d)
                parts.append(d[['year', 'grade', 'sex', 'w', 'y']])
        d = pd.concat(parts); d = d[d.sex.notna() & d.y.notna() & d.grade.isin(['8th', '10th', '12th'])]
        d['wy'] = d.w * d.y
        g = d.groupby(['year', 'sex', 'grade']).agg(wy=('wy', 'sum'), w=('w', 'sum'), n=('y', 'size')).reset_index()
        g['pct'] = g.wy / g.w * 100
        g['outcome_id'], g['measure'], g['definition'] = oid, label, defn
        out.append(g[['outcome_id', 'measure', 'sex', 'grade', 'year', 'pct', 'n', 'definition']])
    r = pd.concat(out)
    comb = r.groupby(['outcome_id', 'measure', 'sex', 'year', 'definition']).pct.mean().reset_index()
    comb['grade'] = 'All grades (mean)'
    return pd.concat([r, comb]).sort_values(['outcome_id', 'sex', 'grade', 'year'])

def to_shared(r):
    lvl = {k: 'L3' for k in SPEC}; lvl['depressive_symptoms'] = 'L2'
    age = {'8th': 'grade_8', '10th': 'grade_10', '12th': 'grade_12', 'All grades (mean)': 'grades_8_10_12_mean'}
    return pd.DataFrame({'country': 'USA', 'source_id': 'us_mtf', 'outcome_id': r.outcome_id, 'level': r.outcome_id.map(lvl),
        'sex': r.sex.map({'Girls': 'F', 'Boys': 'M'}), 'age_group': r.grade.map(age), 'year': r.year.astype(int),
        'value': r.pct.round(6), 'unit': 'pct', 'ci_low': None, 'ci_high': None, 'n': r.n, 'break_flag': 0, 'notes': ''})

if __name__ == '__main__':
    r = build()
    r.to_csv(os.path.join(config.PROCESSED, 'us_mtf_rates.csv'), index=False)
    to_shared(r).to_csv(os.path.join(config.PROCESSED, 'us_mtf.csv'), index=False)
    print('wrote', len(r), 'rows')
