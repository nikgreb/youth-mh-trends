"""Schema checks and 'reproduces the published numbers' checks."""
import os, sys, yaml
import pandas as pd
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
sys.path.insert(0, ROOT); sys.path.insert(0, os.path.join(ROOT, 'analysis'))
import change_table
COLUMNS = ['country', 'source_id', 'outcome_id', 'level', 'sex', 'age_group', 'year', 'value', 'unit', 'ci_low', 'ci_high', 'n', 'break_flag', 'notes']
OUTCOMES = yaml.safe_load(open(os.path.join(ROOT, 'catalog', 'outcomes.yaml')))
SOURCES = {s['id'] for s in yaml.safe_load(open(os.path.join(ROOT, 'catalog', 'sources.yaml')))}

def processed(src): return pd.read_csv(os.path.join(ROOT, 'data', 'processed', f'{src}.csv'))

def test_schema():
    for src in ['us_mtf', 'us_yrbs']:
        d = processed(src)
        assert list(d.columns) == COLUMNS
        assert set(d.source_id) <= SOURCES
        assert set(d.outcome_id) <= set(OUTCOMES)
        assert all(OUTCOMES[o]['level'] == l for o, l in d[['outcome_id', 'level']].drop_duplicates().values)
        assert set(d.sex) <= {'F', 'M', 'All'} and d.value.between(0, 100).all()
        assert not d.duplicated(['source_id', 'outcome_id', 'sex', 'age_group', 'year']).any()

def test_yrbs_matches_cdc_2025_table47():
    d = processed('us_yrbs'); d = d[d.year == 2025].set_index(['outcome_id', 'sex']).value.round()
    cdc = {('persistent_sadness', 'F'): 43, ('persistent_sadness', 'M'): 24, ('suicidal_ideation', 'F'): 18, ('suicidal_ideation', 'M'): 11,
           ('suicide_plan', 'F'): 15, ('suicide_plan', 'M'): 10, ('suicide_attempt', 'F'): 8, ('suicide_attempt', 'M'): 5}
    for k, v in cdc.items(): assert d[k] == v, k

def test_mtf_change_table_as_sent_dec_2026():
    t = change_table.table('us_mtf').set_index(['outcome_id', 'Sex'])
    assert t.loc[('depressive_symptoms', 'Girls'), '2008-10'] == '16.01'
    assert t.loc[('depressive_symptoms', 'Girls'), '% change 2008-10 to 2019'] == '+89.0%'
    assert t.loc[('depressive_symptoms', 'Boys'), '2023-2025'] == '24.44'
    assert t.loc[('self_satisfaction', 'Boys'), 'Improvements started? When?'] == 'No'

def test_yrbs_change_table_baseline():
    t = change_table.table('us_yrbs').set_index(['outcome_id', 'Sex'])
    assert t.loc[('persistent_sadness', 'Girls'), '2009-11'] == '34.9'
    assert t.loc[('suicide_attempt', 'Boys'), 'Improvements started? When?'] == 'Yes, peaked in 2019'
