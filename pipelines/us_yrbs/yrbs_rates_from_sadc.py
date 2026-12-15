"""Weighted % by sex and year for YRBS national (SADC 2025 combined file).
Columns from CDC 2025-SADC-SAS-Input-Program.sas (1-based inclusive)."""
import sys, pandas as pd
src = sys.argv[1]; out = sys.argv[2]
cols = {'year':(114,121),'weight':(125,134),'sex':(162,164),
        'qn26':(381,383),'qn27':(384,386),'qn28':(387,389),'qn29':(390,392)}
df = pd.read_fwf(src, colspecs=[(a-1,b) for a,b in cols.values()], names=list(cols), na_values=['.'])
names = {'qn26':'Persistent sadness/hopelessness','qn27':'Seriously considered suicide',
         'qn28':'Made a suicide plan','qn29':'Attempted suicide'}
rows=[]
for (y,s),g in df.dropna(subset=['sex','weight']).groupby(['year','sex']):
    for q,n in names.items():
        v=g.dropna(subset=[q])
        if len(v)==0: continue
        rows.append(dict(year=int(y),sex={1:'Girls',2:'Boys'}[int(s)],measure=n,
            pct=round(100*v.loc[v[q]==1,'weight'].sum()/v['weight'].sum(),2),n=len(v)))
pd.DataFrame(rows).to_csv(out,index=False)
