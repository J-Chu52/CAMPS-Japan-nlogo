"""Five-factor full-factorial experiment, 1994-2003 (main text Section 5, Table 4, Figures 6-7; Supplementary Fig. S26).
Input : data/validation/factorial_v4.4/fac/F_<R>_<rho>_<tau>_<M>.csv (81 exports; consumer search Z = 3, 4, 5 inside each; 30 runs per cell)
        data/empirical/real-data1.csv
Output: outputs/v4.4/factorial_runs.csv (7,290 run-level outcomes), factorial_results.csv (243 cell means),
        factorial_eta2.csv (two-way ANOVA, eta-squared in per cent), feasible_combinations.csv, table4_ranked_combinations.csv,
        Figure_6_feasible_combinations.png, Figure_7_rx_paths.png, factorial_interactions.png
Run-level outcomes: U and G are means of four-quarter moving averages over ticks 3-40; V is the standard deviation of
quarterly inflation over ticks 3-40; P is the mean annual pension-fund growth 1995-2002.
The design is balanced, so the ANOVA sums of squares are computed directly from cell and marginal means."""
import os, glob, itertools
import numpy as np, pandas as pd, matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy import stats
from _paths import EMP, FAC_DIR, OUT
plt.rcParams['font.family']='DejaVu Sans'
K=['retirement-ages','pension-replace-scale','paygo-rate-scale','mpc-income','consumer-choices']
cols=['[run number]','[step]']+K+['total-unemployment','gdp-growth','Inflation','annual-pension-growth']
def agg(x):
    x=x.sort_values('[step]')
    u=x['total-unemployment'].rolling(4,min_periods=1).mean().values[2:40].mean()
    gg=x['gdp-growth'].rolling(4,min_periods=1).mean().values[2:40].mean()
    v=np.std(x['Inflation'].values[2:40])
    p=x['annual-pension-growth'].values[[3,7,11,15,19,23,27,31,35,39]][1:9].mean()
    return pd.Series({'U':u,'G':gg,'P':p,'V':v})
T=[]
for f in sorted(glob.glob(os.path.join(FAC_DIR,'F_*.csv'))):
    t=pd.read_csv(f,skiprows=6,usecols=cols); t=t[(t['[step]']>=1)&(t['[step]']<=40)]; t['file']=os.path.basename(f); T.append(t)
t=pd.concat(T)
RUNS=t.groupby(K+['file','[run number]']).apply(agg).reset_index()
RUNS.to_csv(os.path.join(OUT,'factorial_runs.csv'),index=False); print('runs',len(RUNS))
CELL=RUNS.groupby(K)[['U','G','P','V']].mean().reset_index()
CELL.to_csv(os.path.join(OUT,'factorial_results.csv'),index=False)
# ---- balanced two-way ANOVA (main effects + all two-way interactions) ----
N={'retirement-ages':'R','pension-replace-scale':'rho','paygo-rate-scale':'tau','mpc-income':'M','consumer-choices':'Z'}
rows=[]
for y in ['U','G','P','V']:
    Y=RUNS[y].values; g=Y.mean(); sst=((Y-g)**2).sum(); n=len(Y); terms=[]
    for a in K:
        m=RUNS.groupby(a)[y].transform('mean').values; terms.append((N[a],((m-g)**2).sum(),RUNS[a].nunique()-1))
    for a,b in itertools.combinations(K,2):
        mab=RUNS.groupby([a,b])[y].transform('mean').values; ma_=RUNS.groupby(a)[y].transform('mean').values; mb=RUNS.groupby(b)[y].transform('mean').values
        terms.append((N[a]+':'+N[b],((mab-ma_-mb+g)**2).sum(),(RUNS[a].nunique()-1)*(RUNS[b].nunique()-1)))
    sse=sst-sum(s for _,s,_ in terms); dfe=n-1-sum(d for _,_,d in terms)
    for name,ss,df in terms:
        F=(ss/df)/(sse/dfe); rows.append({'term':name,'y':y,'eta2':100*ss/sst,'p':stats.f.sf(F,df,dfe)})
E=pd.DataFrame(rows); E.to_csv(os.path.join(OUT,'factorial_eta2.csv'),index=False)
inter=E[E.term.str.contains(':')]; print('interaction terms significant at p<0.001:',int((inter.p<0.001).sum()),'of',len(inter))
print(E.pivot(index='term',columns='y',values='eta2').round(2).to_string())
# interaction heat map (Supplementary Fig. S26)
P_=inter.pivot(index='term',columns='y',values='eta2')[['U','G','V','P']]; P_=P_.loc[P_.max(axis=1).sort_values(ascending=False).index]
fig,ax=plt.subplots(figsize=(9,6)); im=ax.imshow(P_.values,cmap='Reds',aspect='auto',vmin=0)
for i in range(P_.shape[0]):
    for j in range(4): ax.text(j,i,f'{P_.values[i,j]:.2f}',ha='center',va='center',fontsize=8)
ax.set_xticks(range(4)); ax.set_xticklabels(['Unemployment','GDP growth','Inflation volatility','Pension-fund growth']); ax.set_yticks(range(len(P_))); ax.set_yticklabels(P_.index)
plt.colorbar(im,ax=ax,label='eta-squared (% of variance)'); fig.tight_layout(); fig.savefig(os.path.join(OUT,'factorial_interactions.png'),dpi=300); plt.close()
# ---- feasible set and ranking (Table 4) ----
R=CELL
b=R[(R[K[0]]==180)&np.isclose(R[K[1]],0.6)&np.isclose(R[K[2]],1)&np.isclose(R[K[3]],0.9)&(R[K[4]]==4)].iloc[0]
F=R[(R.U<b.U)&(R.G>=0)&(R.P>=0)&(R.V<=1.5*b.V)].sort_values('U'); print('feasible',len(F))
F.to_csv(os.path.join(OUT,'feasible_combinations.csv'),index=False)
Dsingle=R[(R[K[0]]==180)&np.isclose(R[K[1]],0.6)&np.isclose(R[K[2]],1)&np.isclose(R[K[3]],0.9)&(R[K[4]]==5)]
T4=pd.concat([F.head(5).assign(label=[f'Rx {i}' for i in range(1,6)]),Dsingle.assign(label='D'),R.loc[[b.name]].assign(label='Baseline')])
T4=T4[['label']+K+['U','G','P','V']]
T4[['U','G','P','V']]=T4[['U','G','P','V']]*100
T4.round(4).to_csv(os.path.join(OUT,'table4_ranked_combinations.csv'),index=False); print(T4.round(2).to_string(index=False))
strict=F[(F.G>=b.G)&(F.P>=b.P)&(F.V<=b.V)]; print('feasible and no worse than baseline on all four (strict):',len(strict))

# ---------- Figure 6 (panels a and b) ----------
plt.rcParams.update({'font.size':7.5,'axes.spines.top':False,'axes.spines.right':False})
R=RUNS.copy(); K=['retirement-ages','pension-replace-scale','paygo-rate-scale','mpc-income','consumer-choices']
A=R.groupby(K)[['U','G','P','V']].agg(['mean','std']); mean=A.xs('mean',axis=1,level=1)*100; sd=A.xs('std',axis=1,level=1)*100
b=(180,0.6,1.0,0.9,4); bm=mean.loc[b]
F=mean[(mean.U<bm.U)&(mean.G>=0)&(mean.P>=0)&(mean.V<=1.5*bm.V)].sort_values('U')
Dk=(180,0.6,1.0,0.9,5)
tag={F.index[i]:f'Rx {i+1}' for i in range(5)}; tag[Dk]='D'
real=lambda m: int(60+(m-180)/4)
fig=plt.figure(figsize=(7.2,10.2)); gs=fig.add_gridspec(2,1,height_ratios=[2.35,1],hspace=0.3)
top=gs[0].subgridspec(1,4,width_ratios=[1.35,1,1,1],wspace=0.08); bot=gs[1].subgridspec(1,5,width_ratios=[2.2,1,1,1,1],wspace=0.35)
y=np.arange(len(F))[::-1]
lab=[f"{tag.get(k,''):>4}  {real(k[0])} | {k[1]:.2f} | {k[2]:.1f} | {k[3]:.2f} | {int(k[4])}" for k in F.index]
dd=[(bm.U-F.U),(F.P-bm.P),(F.G-bm.G),(F.V-bm.V)]
tt=['Unemployment reduction\n(pp below baseline)','Pension-fund growth\n(pp vs baseline)','GDP growth\n(pp vs baseline)','Inflation volatility\n(pp vs baseline)']
ax0=None; TOPAX=[]
for i,(v,t) in enumerate(zip(dd,tt)):
    a=fig.add_subplot(top[i],sharey=ax0); ax0=ax0 or a; TOPAX.append(a)
    good=(v>=0) if i<3 else (v<=0)
    a.barh(y,v,color=np.where(good,'#2e7d32','#c62828'),height=0.75,edgecolor='none')
    for j,k in enumerate(F.index):
        if k in tag: a.axhspan(y[j]-0.45,y[j]+0.45,color='#fff3c4',zorder=0)
    a.axvline(0,color='k',lw=.7); a.set_title(t,fontsize=7.5,fontweight='bold'); a.tick_params(labelsize=6.5)
    if i==0:
        a.set_yticks(y); a.set_yticklabels(lab,fontsize=6.2,family='monospace')
    else: plt.setp(a.get_yticklabels(),visible=False); a.tick_params(axis='y',length=0)

HDR=('(a) All 34 policy-feasible combinations, ranked by unemployment','Labels: retirement age | replacement rate | contribution scale | propensity to consume | consumer search. Shaded rows are shown in panel (b).')
# bottom
rows=[('Baseline',b)]+[(f'Rx {i+1}',F.index[i]) for i in range(5)]+[('D',Dk)]
a0=fig.add_subplot(bot[0]); yy=np.arange(len(rows))[::-1]
cols=['Age','Repl.','Contr.','Cons.','Search']
a0.set_xlim(-.5,4.5); a0.set_ylim(-.6,len(rows)-.4)
for i,(n,k) in enumerate(rows):
    for j in range(5):
        ch=not np.isclose(k[j],b[j]); up=k[j]>b[j]
        a0.add_patch(plt.Rectangle((j-.46,yy[i]-.4),.92,.8,color='#f4b183' if ch and up else '#9dc3e6' if ch else '#f2f2f2'))
        v=k[j]; s=str(real(v)) if j==0 else (str(int(v)) if j==4 else f'{v:g}')
        a0.text(j,yy[i],s,ha='center',va='center',fontsize=7,fontweight='bold' if ch else 'normal')
a0.set_yticks(yy); a0.set_yticklabels([n for n,_ in rows],fontsize=7.5,fontweight='bold'); a0.set_xticks(range(5)); a0.set_xticklabels(cols,fontsize=6.3); a0.xaxis.tick_top()
for s_ in a0.spines.values(): s_.set_visible(False)
a0.tick_params(length=0)
spec=[('U','Unemployment (%)',True),('G','GDP growth\n(% per quarter)',False),('P','Pension-fund\ngrowth (% per year)',False),('V','Inflation\nvolatility (pp)',True)]
for jj,(c,t,low) in enumerate(spec):
    a=fig.add_subplot(bot[jj+1])
    for i,(n,k) in enumerate(rows):
        m=mean.loc[k,c]; s=sd.loc[k,c]; better=(m<bm[c]) if low else (m>bm[c])
        a.errorbar(m,yy[i],xerr=s,fmt='o',color='#555' if n=='Baseline' else ('#2e7d32' if better else '#c62828'),ms=3.5,capsize=1.5,lw=.9)
    a.axvline(bm[c],color='k',ls='--',lw=.7); a.set_yticks(yy); a.set_yticklabels([]); a.set_ylim(-.6,len(rows)-.4); a.tick_params(axis='y',length=0,labelsize=6.5); a.tick_params(axis='x',labelsize=6.5)
    a.set_title(t,fontsize=7,fontweight='bold'); a.grid(axis='x',alpha=.3)
p0=TOPAX[0].get_position(); fig.text(0.01,p0.y1+0.062,HDR[0],fontsize=8.5,fontweight='bold',va='bottom'); fig.text(0.01,p0.y1+0.048,HDR[1],fontsize=6.5,va='bottom')
pos=a0.get_position(); fig.text(0.01,pos.y1+0.05,'(b) Rx 1–Rx 5, the single-instrument change D and the baseline: settings and outcomes (mean ± 1 SD over 30 runs)',fontsize=8.5,fontweight='bold',va='bottom')
fig.savefig(os.path.join(OUT,'Figure_6_feasible_combinations.png'),dpi=600,bbox_inches='tight',facecolor='white'); plt.close()

# ---------- Figure 7 ----------
cols=['[run number]','[step]','consumer-choices','total-unemployment','gdp-growth','Inflation','annual-pension-growth']
def load(f,z):
    t=pd.read_csv(f,skiprows=6,usecols=cols); t=t[(t['consumer-choices']==z)&(t['[step]']>=1)&(t['[step]']<=40)].sort_values(['[run number]','[step]'])
    S={}
    for k,c in [('U','total-unemployment'),('G','gdp-growth'),('I','Inflation')]:
        S[k]=t.groupby('[run number]')[c].apply(lambda s: s.rolling(4,min_periods=1).mean().reset_index(drop=True)).unstack().mean().values*100
    S['P']=t[t['[step]'].isin(range(8,37,4))].groupby('[step]')['annual-pension-growth'].mean().values*100
    return S
A=load(os.path.join(FAC_DIR,'F_180_0.6_1_0.9.csv'),4); R1=load(os.path.join(FAC_DIR,'F_172_0.55_1.1_0.95.csv'),5); R5=load(os.path.join(FAC_DIR,'F_180_0.6_1_0.95.csv'),5)
r=pd.read_csv(os.path.join(EMP,'real-data1.csv'))
R={'U':pd.Series(r['real unemployment'].values[:40]*100).rolling(4,min_periods=1).mean().values,'G':r['real rgdp growth'].rolling(4,min_periods=1).mean().values[:40]*100,'I':r['real inflation'].rolling(4,min_periods=1).mean().values[:40]*100,'P':r['real pension growth'].dropna().values[1:9]*100}
x=1994+np.arange(40)/4; sl=slice(2,40); xp=np.arange(1995,2003)
fig,ax=plt.subplots(2,2,figsize=(7.2,5.6))
st=[('Observed Japan',R,dict(color='#c62828',ls='--',lw=1.4)),('Model: actual policy',A,dict(color='#7a8796',lw=1.4)),('Model: Rx 1',R1,dict(color='#2e7d32',lw=1.8)),('Model: Rx 5',R5,dict(color='#1565c0',lw=1.8))]
for a,(k,tt) in zip(ax.flat,[('U','(a) Unemployment (4Q MA, %)'),('G','(b) Real GDP growth (4Q MA, %/quarter)'),('P','(c) Pension-fund growth (annual, %)'),('I','(d) Inflation (4Q MA, %/quarter)')]):
    for lab,Sx,kw in st:
        if k=='P': a.plot(xp,Sx[k],marker='o',ms=2.5,label=lab,**kw)
        else: a.plot(x[sl],Sx[k][sl],label=lab,**kw)
    if k=='P': a.axhline(0,color='grey',lw=.5,ls=':')
    a.set_title(tt,fontsize=8,fontweight='bold'); a.tick_params(labelsize=7); a.grid(alpha=.3)
    for s in ['top','right']: a.spines[s].set_visible(False)
ax[0,0].legend(fontsize=6.5,frameon=False)
fig.tight_layout(); fig.savefig(os.path.join(OUT,'Figure_7_rx_paths.png'),dpi=600)
