"""Stack every data/processed/<source>.csv in the shared layout into data/combined/trends_long.csv."""
import os, sys, glob
import pandas as pd
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import config
COLUMNS = ['country', 'source_id', 'outcome_id', 'level', 'sex', 'age_group', 'year', 'value', 'unit', 'ci_low', 'ci_high', 'n', 'break_flag', 'notes']
files = [f for f in sorted(glob.glob(os.path.join(config.PROCESSED, '*.csv'))) if not f.endswith('_rates.csv')]
d = pd.concat([pd.read_csv(f)[COLUMNS] for f in files])
d.to_csv(os.path.join(config.ROOT, 'data', 'combined', 'trends_long.csv'), index=False)
print(len(d), 'rows from', len(files), 'sources')
