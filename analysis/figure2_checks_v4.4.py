"""Figure 2: structural and robustness checks (main text Sections 3.3 and 3.5).
Input : data/validation/theory_pure/p_*.csv; data/validation/scaling-table.csv
Output: outputs/v4.4/Figure_2_structural_and_scaling_checks.png"""
import glob, os, numpy as np, pandas as pd, matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy import stats
from scipy.optimize import curve_fit
from matplotlib.colors import LogNorm
from _paths import THEORY_DIR, VAL, OUT
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':8,'axes.spines.top':False,'axes.spines.right':False})
c=['[run number]','[step]','delta-unemployment','gdp-growth','total-unemployment','vacancy-rate','inflation']
T=[]
for f in sorted(glob.glob(os.path.join(THEORY_DIR,'p_*.csv'))):
    t=pd.read_csv(f,skiprows=6,usecols=c); T.append(t)
s=pd.concat(T); s=s[(s['[step]']>=401)&(s['[step]']<=1000)]
fig=plt.figure(figsize=(7.2,6.4)); gs=fig.add_gridspec(2,6,hspace=0.55,wspace=1.2)
A=[fig.add_subplot(gs[0,0:2]),fig.add_subplot(gs[0,2:4]),fig.add_subplot(gs[0,4:6]),fig.add_subplot(gs[1,0:2]),fig.add_subplot(gs[1,2:4])]
def hb(a,x,y): return a.hexbin(x,y,gridsize=45,cmap='YlGnBu_r',norm=LogNorm(),mincnt=1,linewidths=0)
x,y=s['delta-unemployment']*100,s['gdp-growth']*100; r=stats.linregress(x,y); hb(A[0],x,y); xs=np.linspace(x.min(),x.max(),50)
A[0].plot(xs,r.intercept+r.slope*xs,'r',lw=1.5); A[0].set_title("(a) Okun's law",fontweight='bold'); A[0].set_xlabel('Change in unemployment (pp)'); A[0].set_ylabel('GDP growth (%)')
A[0].text(.97,.97,f'slope {r.slope:.2f}\nr = {r.rvalue:.2f}'.replace('-','−'),transform=A[0].transAxes,ha='right',va='top',fontsize=7,bbox=dict(fc='white',ec='#aaa',boxstyle='round'))
x,y=s['total-unemployment'],s['vacancy-rate']; m=y>0; p,_=curve_fit(lambda u,a,b:a*np.exp(b*u),x[m],y[m],p0=(0.1,-50),maxfev=20000); rho=stats.spearmanr(x,y).correlation
hb(A[1],x*100,y*100); xs=np.linspace(x.min(),x.max(),50); A[1].plot(xs*100,100*p[0]*np.exp(p[1]*xs),'r',lw=1.5)
A[1].set_title('(b) Beveridge curve',fontweight='bold'); A[1].set_xlabel('Unemployment rate (%)'); A[1].set_ylabel('Vacancy rate (%)')
A[1].text(.97,.97,f'Spearman ρ = {rho:.2f}'.replace('-','−'),transform=A[1].transAxes,ha='right',va='top',fontsize=7,bbox=dict(fc='white',ec='#aaa',boxstyle='round'))
x,y=s['total-unemployment']*100,s['inflation']*100; r=stats.linregress(x,y); hb(A[2],x,y); xs=np.linspace(x.min(),x.max(),50)
A[2].plot(xs,r.intercept+r.slope*xs,'r',lw=1.5); A[2].set_title('(c) Phillips curve',fontweight='bold'); A[2].set_xlabel('Unemployment rate (%)'); A[2].set_ylabel('Inflation (% per quarter)')
A[2].text(.97,.97,f'slope {r.slope:.2f}\nr = {r.rvalue:.2f}'.replace('-','−'),transform=A[2].transAxes,ha='right',va='top',fontsize=7,bbox=dict(fc='white',ec='#aaa',boxstyle='round'))
# scaling
d=pd.read_csv(os.path.join(VAL,'scaling-table.csv'),skiprows=6)
d=d.rename(columns={'count households with [age >= 200] / count households with [age < 200]':'dep','total-unemployment':'U','mean [price] of firms':'price','mean [productivity] of firms':'prod','sum [savings] of households / count households':'sav','sum [production-capacity] of firms / count households':'cap','mean [age] of households / 4':'age'})
d['n']=d['n*'].astype(int); e=d[d['[step]']>=37].groupby(['n','[run number]']).mean(numeric_only=True).reset_index()
N=sorted(e.n.unique()); xi=np.arange(len(N))
mu=[e[e.n==n].U.mean()*100 for n in N]; sd=[e[e.n==n].U.std()*100 for n in N]
A[3].errorbar(xi,mu,yerr=sd,fmt='o-',color='#1f4e79',ecolor='#777',capsize=3,ms=4,lw=1.2)
A[3].set_xticks(xi); A[3].set_xticklabels([str(n) for n in N]); A[3].set_xlabel('Population multiplier n*'); A[3].set_ylabel('Unemployment (%), mean ± 1 SD')
A[3].set_title('(d) Unemployment',fontweight='bold'); A[3].set_ylim(0,max(mu)+2*max(sd))
na=np.array(N,float); sl=[]
cols=[('dep','Dependency ratio'),('age','Mean age'),('U','Unemployment'),('price','Price'),('prod','Productivity'),('sav','Savings per capita'),('cap','Capacity per household')]
for k,(cn,lab) in enumerate(cols):
    if cn not in e: continue
    cv=np.array([e[e.n==n][cn].std()/abs(e[e.n==n][cn].mean()) for n in N]); b=np.polyfit(np.log(na),np.log(cv),1)[0]; sl.append(b)
    A[4].plot(na,cv/cv[0],'o-',ms=3,lw=1,alpha=.85,label=f'{lab} ({b:+.2f})'.replace('-','−'))
A[4].plot(na,1/np.sqrt(na/na[0]),'k--',lw=2,label='1/√n* (−0.50)')
A[4].set_xscale('log',base=2); A[4].set_yscale('log'); A[4].set_xticks(N); A[4].set_xticklabels([str(n) for n in N]); A[4].set_xlabel('Population multiplier n*'); A[4].set_ylabel('Cross-run CV relative to n* = 1')
A[4].set_title('(e) Cross-run variation',fontweight='bold'); A[4].legend(fontsize=6.2,frameon=False,loc='upper left',bbox_to_anchor=(1.04,1.0),title='Slope (mean '+f'{np.mean(sl):+.2f}'.replace('-','−')+')',title_fontsize=6.5,alignment='left')
fig.savefig(os.path.join(OUT,'Figure_2_structural_and_scaling_checks.png'),dpi=600,bbox_inches='tight',facecolor='white')
print('unemployment by n*:',[round(float(m),2) for m in mu],'mean CV slope: %.3f'%np.mean(sl))
