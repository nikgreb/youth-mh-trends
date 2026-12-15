# Girls vs boys, mean of the three grades, in the Anglosphere doc's style
import pandas as pd, matplotlib, os, re
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.ticker import PercentFormatter
from matplotlib.backends.backend_pdf import PdfPages
import sys; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); import config
HERE=os.path.join(config.OUTPUTS,'us_mtf'); os.makedirs(os.path.join(HERE,'png_girls_boys'),exist_ok=True)
r=pd.read_csv(os.path.join(config.PROCESSED,'us_mtf_rates.csv'))
C={'Girls':'#f47230','Boys':'#257de0'}; TXT='#191919'; SEC='#666666'
TITLE={'Depressive symptoms':'Depressive Symptoms','Sleep less than 7 hours':'Sleep Less Than 7 Hours Per Day',
 'Satisfied with themselves':'Satisfied with Themselves','Loneliness':'Loneliness','Meaninglessness':'Meaninglessness',
 'Uselessness':'Uselessness','Not much chance at successful life':'Not Much Chance at Successful Life',
 'Enjoy risk taking':'Enjoy Risk Taking','Difficulty thinking or concentrating':'Difficulty Thinking or Concentrating'}
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.edgecolor':'#bbbbbb','xtick.color':SEC,'ytick.color':SEC})
os.makedirs(os.path.join(HERE,'png_girls_boys'),exist_ok=True)
pdf=PdfPages(os.path.join(HERE,'graphs_girls_boys.pdf')); summary=[]
for m in TITLE:
    s=r[(r.measure==m)&(r.grade!='All grades (mean)')]
    grades=sorted(s.grade.unique()); 
    # mean of grades, only in years where every grade that carries the item has data
    w=s.pivot_table(index=['sex','year'],columns='grade',values='pct').dropna()
    avg=w.mean(axis=1).reset_index(name='pct')
    who='USA '+', '.join(g for g in ['8th','10th'] if g in grades)+(', and 12th' if len(grades)>1 else '12th')+' Graders'
    fig,ax=plt.subplots(figsize=(9,4.6))
    ax.axvspan(2010,2015,color='#e3e3e3',lw=0,zorder=0)
    ends=[]
    for sx in ['Girls','Boys']:
        t=avg[avg.sex==sx].sort_values('year').set_index('year').pct
        ax.plot(t.index,t.values,color=C[sx],lw=2,zorder=3)
        chg=(t.iloc[-1]/t[2010]-1)*100
        ends.append([t.iloc[-1],sx,chg]); summary.append((m,sx,t[2010],t.iloc[-1],chg))
    ymax=max(avg.pct.max()*1.15,10)
    ends.sort(); 
    if ends[1][0]-ends[0][0]<ymax*0.13: ends[1][0]=ends[0][0]+ymax*0.13
    x_end=avg.year.max()
    for yv,sx,chg in ends:
        ax.text(x_end+0.8,yv+ymax*0.022,sx,color=C[sx],fontsize=12,fontweight='bold',va='bottom')
        ax.text(x_end+0.8,yv,f"{abs(chg):.0f}% {'increase' if chg>=0 else 'decrease'} since 2010",color=C[sx],fontsize=8.5,va='top')
    ax.set_xlim(avg.year.min()-0.5,x_end+0.5); ax.set_ylim(0,ymax)
    ax.yaxis.set_major_formatter(PercentFormatter(decimals=0))
    yrs=list(range(int(avg.year.min()),int(x_end)+1))
    ax.set_xticks(yrs); ax.set_xticklabels([str(y) if (y-yrs[0])%2==0 else '' for y in yrs],rotation=90,fontsize=8)
    ax.grid(axis='y',color='#e6e6e6'); ax.set_axisbelow(True)
    for sp in ['top','right']: ax.spines[sp].set_visible(False)
    ax.set_ylabel('Percent of U.S. Students',color=TXT,fontsize=11)
    ax.set_title(f'{TITLE[m]} ({who})',loc='left',color='#444444',fontsize=12,fontweight='bold',pad=12)
    defn=s.definition.dropna().iloc[0].replace(' [2021 interpolated]','')
    note=f'{defn}. Average of grades; weighted, one-year buckets. Grey band = 2010-2015. Source: Monitoring the Future.'
    if m=='Depressive symptoms': note+=' Students skipping an item are excluded (corrected Dec 2026). 2021 8th/10th uses the random subsample shown all six items.'
    fig.text(0.02,0.01,note,color=SEC,fontsize=7.5,wrap=True)
    fig.subplots_adjust(left=0.09,right=0.78,top=0.88,bottom=0.17)
    fig.savefig(os.path.join(HERE,'png_girls_boys',re.sub('[^a-z0-9]+','_',m.lower()).strip('_')+'.png'),dpi=160)
    pdf.savefig(fig); plt.close(fig)
pdf.close()
print(pd.DataFrame(summary,columns=['measure','sex','2010','latest','pct_change']).round(1).to_string())
