"""One-at-a-time sensitivity analysis, 1994-2003 (main text Section 4, Figure 5, Table 5; Supplementary Note 5, Tables S10-S13).
Input : data/validation/sensitivity_oat/oat/J_*.csv (26 parameters x 4 levels + baseline, 100 runs each); data/empirical/real-data1.csv
Output: outputs/v4.4/oat_effect_sizes.csv (Cohen's d, level and RMSE effects), oat_levels.csv, Figure_5_oat_level_effects.png"""
import os, glob, re
import pandas as pd, numpy as np, matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.colors import TwoSlopeNorm
from _paths import EMP, OAT_DIR, OUT
R=pd.read_csv(os.path.join(EMP,'real-data1.csv'))
ma=lambda x: pd.Series(x).rolling(4,min_periods=1).mean().values
real={'U':ma(R['real unemployment'].values)[2:40],'G':ma(R['real rgdp growth'].values)[2:40],'I':ma(R['real inflation'].values)[2:40]}
rp=R['real pension growth'].dropna().values[1:9]
VAR={'U':'total-unemployment','G':'gdp-growth','I':'Inflation'}
def runstats(g):
    out={}
    for k,v in VAR.items():
        a=ma(g.sort_values('[step]')[v].values[:40])[2:40]
        out[k+'_lvl']=a.mean(); out[k+'_rmse']=np.sqrt(np.mean((a-real[k])**2))
    p=g.sort_values('[step]')['annual-pension-growth'].values[:40][[3,7,11,15,19,23,27,31,35,39]][1:9]
    out['P_lvl']=p.mean(); out['P_rmse']=np.sqrt(np.mean((p-rp)**2))
    out['firms']=g['count firms'].values[-1]
    return pd.Series(out)
def load(f):
    t=pd.read_csv(f,skiprows=6); t=t[(t['[step]']>=1)&(t['[step]']<=40)]
    return t
base=load(os.path.join(OAT_DIR,'J_base.csv')); B=base.groupby('[run number]').apply(runstats)
def d(a,b):
    s=np.sqrt((a.var(ddof=1)+b.var(ddof=1))/2); return (b.mean()-a.mean())/s if s>0 else np.nan
rows=[]; lv=[]
import collections
G=collections.defaultdict(list)
for f in sorted(glob.glob(os.path.join(OAT_DIR,'J_*.csv'))):
    m=re.match(r'J_(.+)_([^_]+)\.csv$',os.path.basename(f))
    if not m or 'special-benefit' in f: continue
    G[m.group(1)].append(f)
for par,fs in G.items():
    t=pd.concat([load(f) for f in fs])
    S=t.groupby([par,'[run number]']).apply(runstats).reset_index()
    levels=sorted(S[par].unique())
    lo,hi=S[S[par]==levels[0]],S[S[par]==levels[-1]]
    r={'parameter':par,'low':levels[0],'high':levels[-1]}
    for k in ['U','G','I','P']:
        r['d_lvl_'+k]=d(lo[k+'_lvl'],hi[k+'_lvl']); r['d_rmse_'+k]=d(lo[k+'_rmse'],hi[k+'_rmse'])
    rows.append(r)
    for L in levels:
        x=S[S[par]==L]; lv.append({'parameter':par,'level':L,'U%':100*x.U_lvl.mean(),'G%':100*x.G_lvl.mean(),'I%':100*x.I_lvl.mean(),'P%':100*x.P_lvl.mean(),'U_rmse':x.U_rmse.mean(),'firms':x.firms.mean()})
lv.append({'parameter':'BASELINE','level':'','U%':100*B.U_lvl.mean(),'G%':100*B.G_lvl.mean(),'I%':100*B.I_lvl.mean(),'P%':100*B.P_lvl.mean(),'U_rmse':B.U_rmse.mean(),'firms':B.firms.mean()})
D=pd.DataFrame(rows); D['max_abs_lvl']=D[[c for c in D if c.startswith('d_lvl')]].abs().max(axis=1)
D=D.sort_values('max_abs_lvl',ascending=False)
D.round(2).to_csv(os.path.join(OUT,'oat_effect_sizes.csv'),index=False); pd.DataFrame(lv).round(4).to_csv(os.path.join(OUT,'oat_levels.csv'),index=False)
pd.set_option('display.width',250)
print(D.round(2).to_string(index=False))
print(pd.DataFrame(lv)[lambda x:x.parameter.isin(['job-applications','BASELINE'])].round(3).to_string(index=False))

# ---------- Figure 4 ----------
D=D.set_index('parameter'); L=pd.DataFrame(lv); L=L[L.parameter!='BASELINE'].copy(); L['level']=L['level'].astype(float)
plt.rcParams['font.family']='DejaVu Sans'
COUNT=[('policy-rate-shift','Policy rate shift','pp'),('deposit-rate-shift','Deposit rate shift','pp'),('credit-thre','Credit threshold',''),('default-tole','Default tolerance',''),('debt-repayment-rate','Debt repayment rate',''),('consumer-choices','Consumer search breadth','firms'),('job-applications','Job-application breadth','firms'),('retirement-ages','Retirement age','model age'),('productivity-growth-shift','Productivity growth shift','pp/yr'),('wage-growth-shift','Wage growth shift','pp/yr'),('mpc-income','MPC out of income','')]
RATE=[('entrant-scale','Entrant scale'),('cohort-rate-scale','Cohort-rate scale'),('death-prob-shift','Death probability scale'),('pension-replace-scale','Replacement rate'),('paygo-rate-scale','Contribution rate'),('mpc-wealth','MPC out of wealth'),('reorganization-prob','Reorganisation probability'),('profit-tax-rate','Profit tax rate'),('credit-memory-window','Credit memory window'),('contract-length','Contract length'),('price-adjustments','Price adjustment'),('production-adjustment','Production adjustment'),('theta-scale','θ scale'),('ini-savings-level','Initial savings S0'),('ini-firm-cash-level','Initial firm cash B0')]
def g(x):
    s=('%g'%x); return s.replace('-','−')
labs=[]
for k,n,u in COUNT:
    lv=sorted(L[L.parameter==k].level); labs.append(f'{n}  [{g(lv[0])} to {g(lv[-1])}{" "+u if u else ""}]')
for k,n in RATE:
    lv=sorted(L[L.parameter==k].level)
    labs.append(f'{n}  [×0.75 to ×1.25]' if (np.isclose(lv[0],0.75) and np.isclose(lv[-1],1.25)) else f'{n}  [{g(lv[0])} to {g(lv[-1])}]')
keys=[c[0] for c in COUNT]+[r[0] for r in RATE]
# check rate-scale levels
for k,_ in RATE:
    lv=sorted(L[L.parameter==k].level)
    pass
M=np.array([[D.loc[k,'d_lvl_'+x] for x in 'UGIP'] for k in keys])
fig,ax=plt.subplots(figsize=(8.6,9.6))
im=ax.imshow(np.clip(M,-15,15),cmap='RdBu_r',norm=TwoSlopeNorm(0,-15,15),aspect='auto')
for i in range(M.shape[0]):
    for j in range(4):
        v=M[i,j]; ax.text(j,i,f'{v:+.2f}'.replace('-','−'),ha='center',va='center',fontsize=7,color='white' if abs(v)>9 else 'black')
nC=len(COUNT)
ax.axhline(nC-0.5,color='k',lw=1.2)
ax.set_xticks(range(4)); ax.set_xticklabels(['Unemployment','GDP growth','Inflation\n(mean)','Pension-fund\ngrowth'],fontsize=8)
ax.xaxis.tick_top(); ax.set_yticks(range(len(keys))); ax.set_yticklabels(labs,fontsize=7.5); ax.tick_params(axis='y',length=0,pad=4)
cb=plt.colorbar(im,ax=ax,fraction=0.04,pad=0.02); cb.set_label("Cohen's d, lowest vs highest tested level (clipped at ±15)",fontsize=8)
fig.tight_layout()
fig.subplots_adjust(left=0.47)
for (a,b,t) in [(0,nC-1,'(a) Count-shift group\nadditive changes'),(nC,len(keys)-1,'(b) Rate-scale group\nproportional changes')]:
    pos=ax.get_position(); ymid=pos.y1-(a+b+1)/2/len(keys)*(pos.y1-pos.y0)
    fig.text(0.015,ymid,t,rotation=90,va='center',ha='left',fontsize=8.5,fontweight='bold')
    y0=pos.y1-a/len(keys)*(pos.y1-pos.y0); y1=pos.y1-(b+1)/len(keys)*(pos.y1-pos.y0)
    fig.add_artist(plt.Line2D([0.055,0.055],[y1+0.004,y0-0.004],color='k',lw=1.5))
fig.savefig(os.path.join(OUT,'Figure_5_oat_level_effects.png'),dpi=600); plt.close()
