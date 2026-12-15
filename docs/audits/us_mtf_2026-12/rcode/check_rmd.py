"""Static + data check of Nik's R chunks: for each single-variable flag chunk, find
(a) values present in the data that the case_when does not list (become NA),
(b) per year, the share of the denominator (rows kept by the filters) whose flag is NA,
    which the R code counts as 'not flagged' because total sums all kept rows."""
import re, sys, pandas as pd, numpy as np
B='/mnt/project-files/'
FILES={'form%d_12th'%i:f'{B}12th Grade, Fully Cleaned Files/12thGrade_Form{i}_Cleaned.csv' for i in range(1,7)}
FILES.update({'form%d_8th_10th'%i:f'{B}8th and 10th Grade, Fully Cleaned Files/8th_10thGrade_Form{i}_Cleaned.csv' for i in range(1,5)})
cache={}
def load(k):
    if k not in cache:
        d=pd.read_csv(FILES[k],dtype=str,low_memory=False)
        d['year']=pd.to_numeric(d.YEAR_OF_ADMIN); d.loc[d.year<100,'year']+=1900
        d['w']=pd.to_numeric(d[[c for c in d.columns if 'WEIGHT' in c][0]]); cache[k]=d
    return cache[k]
def clist(s): return re.findall(r'"([^"]*)"',s)
out=[]
for fn in sys.argv[1:]:
    t=open(B+fn).read()
    starts=[m.start() for m in re.finditer(r'\n\w+ <- form\d_\w+ %>%',t)]+[len(t)]
    for a,b in zip(starts[:-1],starts[1:]):
        blk=t[a:b]; line=t[:a].count('\n')+2
        m=re.match(r'\n(\w+) <- (form\d_\w+)',blk); name,src=m.groups()
        fl=re.search(r'(\w+_flag) = case_when\((.*?)\n\s*\)\)',blk,re.S)
        if not fl: out.append(dict(file=fn,line=line,chunk=name,status='not auto-checked (multi-item or numeric scale)')); continue
        flag,body=fl.groups()
        conds=re.findall(r'`([^`]+)` %in% c\(([^)]*)\)\s*~\s*(\S+)',body)
        vars_={c[0] for c in conds}
        if len(vars_)!=1 or 'TRUE' in body:
            out.append(dict(file=fn,line=line,chunk=name,flag=flag,status='not auto-checked (multi-variable flag)')); continue
        var=vars_.pop(); ones=[v for c in conds if c[2].startswith('1') for v in clist(c[1])]; zeros=[v for c in conds if c[2].startswith('0') for v in clist(c[1])]
        d=load(src)
        if var not in d: out.append(dict(file=fn,line=line,chunk=name,flag=flag,var=var,status='VARIABLE NOT IN FILE')); continue
        x=d
        g=re.search(r'filter\(GRADE == "(\w+)"\)',blk)
        if g: x=x[x.GRADE==g.group(1)]
        for fv,vals in re.findall(r'filter\(!`([^`]+)` %in% (c\([^)]*\)|"[^"]*")\)',blk):
            x=x[~x[fv].isin(clist(vals))]   # NA %in% c(...) is FALSE in R, so NA rows are kept, same as here
        for fv,vals in re.findall(r'filter\(`([^`]+)` %in% (c\([^)]*\)|"[^"]*")\)',blk):
            if fv in x: x=x[x[fv].isin(clist(vals))]
        listed=set(ones)|set(zeros)
        unl=x[var].fillna('<blank>'); unl=unl[~unl.isin(listed)]
        na_share=(x.w*(~x[var].isin(listed))).groupby(x.year).sum()/x.w.groupby(x.year).sum()
        # years where the item was actually asked
        asked=x[var].isin(listed).groupby(x.year).mean(); yrs=asked[asked>0.05].index
        bad=na_share.loc[yrs]; bad=bad[bad>0.005]
        out.append(dict(file=fn,line=line,chunk=name,flag=flag,var=var,grade=g.group(1) if g else ('12th' if '12th' in src else '8th+10th'),
            unlisted_values=dict(unl.value_counts().head(4)), years_affected=len(bad),
            worst=', '.join(f'{int(k)}: {v*100:.0f}%' for k,v in bad.sort_values(ascending=False).head(4).items()),
            status='DENOMINATOR INCLUDES UNFLAGGED ROWS' if len(bad) else 'ok'))
r=pd.DataFrame(out); r.to_csv(B+'mtf-replication/audit/rcode/rmd_chunk_check.csv',index=False)
pd.set_option('display.width',250); pd.set_option('display.max_colwidth',70)
print(r[['file','line','chunk','var','grade','status','years_affected','worst','unlisted_values']].to_string())
