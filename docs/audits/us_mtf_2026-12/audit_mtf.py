"""Independent MTF series for auditing the hand-built graphs.
Variants per measure:
  nik      = replicated original rules (forms as in the doc, original missing-data handling)
  den_only = original forms, non-responders dropped (depression: >=5 of 6 items answered)
  audit    = every form carrying the item pooled, non-responders dropped
Grade-level weighted %; 'All grades' = mean of grade rates (same as original)."""
import pandas as pd, numpy as np, os
B='/mnt/project-files/'
F12={i:f'{B}12th Grade, Fully Cleaned Files/12thGrade_Form{i}_Cleaned.csv' for i in range(1,7)}
F810={i:f'{B}8th and 10th Grade, Fully Cleaned Files/8th_10thGrade_Form{i}_Cleaned.csv' for i in range(1,5)}
AG={'Disagree':1,'Mostly Disagree':2,'Neither':3,'Mostly Agree':4,'Agree':5}
ITEMS=['LIFE_MEANINGLESS','I_ENJOY_LIFE','FUTURE_HOPELESS','I_DO_WRONG_THING','MY_LIFE_NT_USEFL','GOOD_TO_BE_ALIVE']; REV={'I_ENJOY_LIFE','GOOD_TO_BE_ALIVE'}
_cache={}
def load(g,i):
    if (g,i) in _cache: return _cache[(g,i)]
    f=(F12 if g==12 else F810)[i]; d=pd.read_csv(f,low_memory=False,dtype=str)
    d['year']=pd.to_numeric(d.YEAR_OF_ADMIN); d.loc[d.year<100,'year']+=1900
    d['w']=pd.to_numeric(d[[c for c in d.columns if 'WEIGHT' in c][0]])
    d['grade']=d['GRADE'] if 'GRADE' in d else '12th'
    d['sex']=d["R'S_SEX"].map({'Female':'Girls','Male':'Boys'})
    _cache[(g,i)]=d; return d
def agree(c): return lambda d: d[c].map(AG).pipe(lambda s:(s>=4).astype(float).where(s.notna()))
def dep(mode):
    def f(d):
        m=pd.DataFrame({c:(6-d[c].map(AG) if c in REV else d[c].map(AG)) for c in ITEMS}); n=m.notna().sum(axis=1)
        if mode=='nik': return ((m.mean(axis=1)>=3)&(n==6)).astype(float)
        return (m.mean(axis=1)>=3).astype(float).where(n>=5)
    return f
SL={'Every Day':0,'Nearly Every Day':0,'Most Days':0,'Sometimes':1,'Seldom':1,'Never':1}
def sleep(d): return d['OFTN_7HRS_SLEEP'].map(SL)
def think(d):
    asked=d['#DA DFCT THINK'].notna().groupby(d.year).transform('any'); c=d['#DA DFCT THINK'].fillna('None')
    return c.isin(['10-19 Days','20+ Days']).astype(float).where((c!='Missing')&asked)
# measure: (fn(mode), original forms, all forms carrying the item)
M={
 'Depressive symptoms':(dep,{12:[6],810:[2]},{12:[5,6],810:[2,4]}),
 'Sleep less than 7 hours':(lambda m:sleep,{12:[2],810:[2]},{12:[2,5],810:[2]}),
 'Satisfied with themselves':(lambda m:agree('SATISFD_W_MYSELF'),{12:[5],810:[2]},{12:[2,5,6],810:[2]}),
 'Loneliness':(lambda m:agree('OFTN_FEEL_LONELY'),{12:[5],810:[3]},{12:[5],810:[1,3]}),
 'Meaninglessness':(lambda m:agree('LIFE_MEANINGLESS'),{12:[6],810:[2]},{12:[5,6],810:[2,4]}),
 'Uselessness':(lambda m:agree('MY_LIFE_NT_USEFL'),{12:[5],810:[2]},{12:[2,5,6],810:[2,4]}),
 'Not much chance at successful life':(lambda m:agree('PPL_LK_ME_-CHANC'),{12:[5]},{12:[5]}),
 'Enjoy risk taking':(lambda m:agree('LIKE_RISK_SOME_X'),{12:[2],810:[2]},{12:[2,5,6],810:[1,2,3,4]}),
 'Difficulty thinking or concentrating':(lambda m:think,{12:[1]},{12:[1]}),
}
def series(fn,forms):
    parts=[]
    for g,fl in forms.items():
        for i in fl:
            d=load(g,i); y=fn(d)
            if 'ITEMS' and fn.__name__=='f' and set(ITEMS)-set(d.columns): continue
            x=d.assign(y=y)[['year','grade','sex','w','y']]; parts.append(x)
    x=pd.concat(parts); x=x[x.sex.notna()&x.y.notna()&x.grade.isin(['8th','10th','12th'])]
    # depression: a form only counts in years where all six items were asked on it
    g=x.assign(wy=x.w*x.y).groupby(['year','sex','grade']).agg(wy=('wy','sum'),w=('w','sum'),n=('y','size'))
    g['pct']=g.wy/g.w*100; return g[['pct','n']].reset_index()
rows=[]
for m,(fn,orig,allf) in M.items():
    for var,mode,forms in [('nik','nik',orig),('den_only','audit',orig),('audit','audit',allf)]:
        f=fn(mode)
        if m=='Depressive symptoms':
            # restrict 12th form 5 to 2016+ (before that it lacks 3 of the 6 items)
            forms_use=forms
        s=series(f,forms)
        if m=='Depressive symptoms' and var=='audit':
            pass
        s['measure']=m; s['variant']=var; rows.append(s)
r=pd.concat(rows)
# original 2021 rule for depression: 8th/10th 2021 = mean(2020, 2022)
k=(r.measure=='Depressive symptoms')&(r.variant=='nik')
for (sx,gr),t in r[k&r.grade.isin(['8th','10th'])].groupby(['sex','grade']):
    v=t.set_index('year').pct; r.loc[k&(r.sex==sx)&(r.grade==gr)&(r.year==2021),'pct']=(v[2020]+v[2022])/2
# grade average only where every grade carrying the item has data
w=r.pivot_table(index=['measure','variant','sex','year'],columns='grade',values='pct')
need={m:(['12th'] if set(o.keys())=={12} else ['8th','10th','12th']) for m,(f,o,a) in M.items()}
avg=[]
for (m,v,sx,yr),row in w.iterrows():
    vals=row[need[m]]
    if vals.notna().all(): avg.append((m,v,sx,yr,vals.mean()))
avg=pd.DataFrame(avg,columns=['measure','variant','sex','year','pct']); avg['grade']='All grades'
out=pd.concat([r,avg]); out.to_csv(os.path.join(os.path.dirname(os.path.abspath(__file__)),'audit_series.csv'),index=False)
print('done',len(out))
