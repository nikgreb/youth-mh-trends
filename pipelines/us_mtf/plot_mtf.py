import pandas as pd, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
import os, sys; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); import config
OUT=os.path.join(config.OUTPUTS,'us_mtf'); os.makedirs(os.path.join(OUT,'png_by_grade'),exist_ok=True)
r=pd.read_csv(os.path.join(config.PROCESSED,'us_mtf_rates.csv'))
C={'8th':'#257de0','10th':'#f47230','12th':'#00b894'}
TXT='#191919'; SEC='#666666'
plt.rcParams.update({'font.size':10,'axes.edgecolor':'#cccccc','axes.labelcolor':SEC,'xtick.color':SEC,'ytick.color':SEC,'font.family':'DejaVu Sans'})
pdf=PdfPages(os.path.join(OUT,'graphs_by_grade.pdf'))
import os, re

for m in r.measure.unique():
    s=r[r.measure==m]; defn=s.definition.dropna().iloc[0]
    fig,axs=plt.subplots(1,2,figsize=(11,4.4),sharey=True)
    ymax=s[s.grade!='All grades (mean)'].pct.max()
    for ax,sx in zip(axs,['Girls','Boys']):
        ax.axvspan(2019.5,2021.5,color='#eeeeee',lw=0)
        ends=[]
        for gr in ['8th','10th','12th']:
            t=s[(s.sex==sx)&(s.grade==gr)].sort_values('year')
            if t.empty: continue
            ax.plot(t.year,t.pct,color=C[gr],lw=2)
            ends.append([t.pct.iloc[-1],gr,t.year.iloc[-1]])
        ends.sort(); gap=ymax*0.07
        for i in range(1,len(ends)):
            if ends[i][0]-ends[i-1][0]<gap: ends[i][0]=ends[i-1][0]+gap
        for yv,gr,xv in ends: ax.annotate(gr,(xv,yv),xytext=(5,0),textcoords='offset points',va='center',color=TXT,fontsize=9)
        ax.set_title(sx,loc='left',color=TXT,fontsize=11,fontweight='bold')
        ax.grid(axis='y',color='#eeeeee'); ax.set_axisbelow(True)
        for sp in ['top','right']: ax.spines[sp].set_visible(False)
        ax.set_xlim(s.year.min()-1,2028); ax.set_ylim(0,ymax*1.12)
    axs[0].set_ylabel('Percent of students')
    fig.suptitle(f'{m} (USA, Monitoring the Future)',x=0.06,ha='left',color=TXT,fontsize=13,fontweight='bold')
    fig.text(0.06,0.885,f'{defn}. Weighted, one-year buckets. Grey band = 2020-21.',color=SEC,fontsize=9)
    fig.text(0.06,0.01,'Source: Monitoring the Future student files cleaned by N. Greb; replicated rates.'+(' Students skipping an item excluded (corrected Dec 2026); 2021 8th/10th uses the subsample shown all items.' if m=='Depressive symptoms' else ''),color=SEC,fontsize=8)
    fig.tight_layout(rect=(0.04,0.03,1,0.86))
    fig.savefig(os.path.join(OUT,'png_by_grade',f"{re.sub('[^a-z0-9]+','_',m.lower()).strip('_')}.png"),dpi=160)
    pdf.savefig(fig); plt.close(fig)
pdf.close()
