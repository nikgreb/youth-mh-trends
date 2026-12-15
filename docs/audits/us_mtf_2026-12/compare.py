import pandas as pd, os
H=os.path.dirname(os.path.abspath(__file__))
s=pd.read_csv(os.path.join(H,'audit_series.csv'))
p=s.pivot_table(index=['measure','sex','grade','year'],columns='variant',values='pct').reset_index()
p['diff_den']=p.den_only-p.nik; p['diff_audit']=p.audit-p.nik
p.to_csv(os.path.join(H,'audit_year_by_year.csv'),index=False)
# sanity: nik variant vs doc
doc=pd.read_csv(os.path.join(H,'..','replication_check.csv'))
a=p[p.grade=='All grades']
def per(x,lab):
    yrs={'2010':[2010],'2019':[2019],'2020-21':[2020,2021],'2023-25':[2023,2024,2025]}[lab]; return x[x.year.isin(yrs)].nik.mean()
doc['nik_again']=[per(a[(a.measure==m)&(a.sex==sx)],pp) for m,sx,pp in zip(doc.measure,doc.sex,doc.period)]
print('max |nik variant - doc|:',(doc.nik_again-doc.doc).abs().max().round(3))
# summary per measure x sex on grade average, 2010 onward
rows=[]
for (m,sx),t in a.groupby(['measure','sex']):
    t=t.set_index('year')
    def chg(col): return (t[col].iloc[-1]/t[col].get(2010)-1)*100
    def pk(col):
        x=t[col].loc[2015:]; return int(x.idxmax()) if m not in('Satisfied with themselves','Enjoy risk taking') else int(x.idxmin())
    rows.append(dict(measure=m,sex=sx,
      orig_2010=t.nik.get(2010),audit_2010=t.audit.get(2010),orig_2025=t.nik.iloc[-1],audit_2025=t.audit.iloc[-1],
      orig_chg=chg('nik'),audit_chg=chg('audit'),orig_peak=pk('nik'),audit_peak=pk('audit'),
      max_abs_diff_any_year=t.diff_audit.abs().max(),mean_abs_diff=t.diff_audit.abs().mean(),
      den_effect_mean=t.diff_den.mean()))
S=pd.DataFrame(rows).round(2); S.to_csv(os.path.join(H,'audit_summary.csv'),index=False); print(S.to_string())
g=p[p.grade!='All grades']
big=g[g.diff_audit.abs()>1]
print('\ngrade-level year cells with |audit-orig|>1pt:',len(big),'of',g.diff_audit.notna().sum())
print(big.groupby('measure').size().to_dict())
