import pandas as pd, matplotlib, os
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
H=os.path.dirname(os.path.abspath(__file__))
p=pd.read_csv(os.path.join(H,'audit_year_by_year.csv')); a=p[p.grade=='All grades']
C={'Girls':'#f47230','Boys':'#257de0'}
ms=['Depressive symptoms','Meaninglessness','Enjoy risk taking','Satisfied with themselves','Uselessness','Sleep less than 7 hours','Loneliness','Not much chance at successful life','Difficulty thinking or concentrating']
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':9,'axes.edgecolor':'#bbbbbb','xtick.color':'#666','ytick.color':'#666'})
fig,axs=plt.subplots(3,3,figsize=(13,10))
for ax,m in zip(axs.flat,ms):
    t=a[(a.measure==m)&(a.year>=2005)]
    for sx in ['Girls','Boys']:
        u=t[t.sex==sx].sort_values('year')
        ax.plot(u.year,u.nik,color=C[sx],lw=2); ax.plot(u.year,u.audit,color=C[sx],lw=1.6,ls=(0,(3,2)))
    ax.set_title(m,loc='left',fontsize=10,fontweight='bold',color='#191919'); ax.grid(axis='y',color='#eee')
    for sp in ['top','right']: ax.spines[sp].set_visible(False)
    ax.set_ylim(0,max(t[['nik','audit']].max())*1.15); ax.set_xticks([2005,2010,2015,2020,2025])
fig.legend([Line2D([],[],color='#444',lw=2),Line2D([],[],color='#444',lw=1.6,ls=(0,(3,2))),Line2D([],[],color=C['Girls'],lw=3),Line2D([],[],color=C['Boys'],lw=3)],
           ['Original method (doc)','Audit method','Girls','Boys'],loc='upper center',ncol=4,frameon=False,bbox_to_anchor=(0.5,0.985))
fig.suptitle('MTF audit: original vs audit series, average of grades, % of students, 2005-2025',x=0.01,ha='left',y=0.94,fontsize=12,fontweight='bold')
fig.text(0.01,0.005,'Audit method: every form carrying the item pooled, non-responders dropped (depression: 5+ of 6 items answered), 2021 depression uses the real split-sample data. Lines overlap where nothing changed.',fontsize=8,color='#666')
fig.tight_layout(rect=(0,0.02,1,0.92)); fig.savefig(os.path.join(H,'audit_comparison.png'),dpi=150); fig.savefig(os.path.join(H,'audit_comparison.pdf'))
