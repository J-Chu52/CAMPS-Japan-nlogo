"""
Section 5.2: Internal validity — demographic reproduction and mortality validation.

Population basis: Employees' Pension Insurance (EPI) population, the same basis as the model's
initial population: insured persons below the retirement age grossed up by 1/(1 − u), plus 老齢
right holders at or above it (data/empirical/sources/21_厚生年金人口年龄分布（人口再现验证）).

Inputs
  data/empirical/real-data1.csv, real-data2.csv   columns 'real epi agents start', 'real epi agents end',
                                                  'real epi dependency ratio'
  data/empirical/real death prob.csv              Japan 1990–1999 life table (18 bins)
  data/validation/demographic validation 1994-2003-table.csv
  data/validation/demographic validation 2009-2018-table.csv
      model agents counted on the same basis: covered persons below the retirement age (employed or
      unemployed) plus everyone at or above it; the non-covered pool is excluded.
Outputs (outputs/)
  fig04_demographic_reproduction.png   rows: 1994–2003, 2009–2018; columns: start, end, dependency ratio
  fig05_mortality_validation.png       1994–2003 run, all households
"""
import os
import numpy as np, pandas as pd
import matplotlib.pyplot as plt
from matplotlib.patches import Patch

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EMP = os.path.join(REPO, 'data', 'empirical'); VAL = os.path.join(REPO, 'data', 'validation')
OUT = os.environ.get('DEMO_OUT', os.path.join(REPO, 'outputs')); os.makedirs(OUT, exist_ok=True)
ACT, MOD = '#888888', '#1f4e79'
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 10, 'axes.spines.top': False, 'axes.spines.right': False})
G15 = ['15-19','20-24','25-29','30-34','35-39','40-44','45-49','50-54','55-59','60-64','65-69','70-74','75-79','80-84','85+']
G18 = G15[:-1] + ['85-89','90-94','95-99','100+']
EPI = ' and (covered? or (age >= retirement-age and covered-employment-quarters >= 80))'
BINS = [(a, a + 20) for a in range(0, 360, 20)]
epi_cols = [f'count households with [age >= {a} and age < {b}{EPI}]' for a, b in BINS]
all_cols = [f'count households with [age >= {a} and age < {b}]' for a, b in BINS]
dep_col = f'count households with [age >= 200{EPI}] / count households with [age < 200{EPI}]'
death_cols = ['deaths-15-19','deaths-20-24','deaths-25-29','deaths-30-34','deaths-35-39','deaths-40-44','deaths-45-49',
              'deaths-50-54','deaths-55-59','deaths-60-64','deaths-65-69','deaths-70-74','deaths-75-79','deaths-80-84',
              'deaths-85-89','deaths-90-94','deaths-95-99','deaths-100plus']
to15 = lambda v: np.r_[v[:14], v[14:].sum()]
share = lambda v: 100 * v / v.sum()

PER = [dict(name='1994–2003', fy0=1993, real='real-data1.csv', sim='demographic validation 1994-2003-table.csv', ret='60'),
       dict(name='2009–2018', fy0=2008, real='real-data2.csv', sim='demographic validation 2009-2018-table.csv', ret='65')]
fig, ax = plt.subplots(2, 3, figsize=(15, 10), gridspec_kw={'width_ratios': [1, 1, 1.15]})
y = np.arange(15); h = 0.4
for row, P in enumerate(PER):
    R = pd.read_csv(os.path.join(EMP, P['real']))
    real_start = R['real epi agents start'].dropna().values[:15].astype(float)
    real_end = R['real epi agents end'].dropna().values[:15].astype(float)
    S = pd.read_csv(os.path.join(VAL, P['sim']), skiprows=6)
    m0 = to15(S[S['[step]'] == S['[step]'].min()][epi_cols].mean().values)
    m40 = to15(S[S['[step]'] == 40][epi_cols].mean().values)
    for col, (rv, mv, ttl) in enumerate([(real_start, m0, f'A. Initial age structure\n(FY{P["fy0"]} year-end)'),
                                         (real_end, m40, f'B. End-of-window age structure\n(FY{P["fy0"]+10} year-end)')]):
        a = ax[row, col]; rs, ms = share(rv), share(mv)
        r = np.corrcoef(rs, ms)[0, 1]; rmse = np.sqrt(np.mean((rs - ms) ** 2))
        a.barh(y + h/2, rs, height=h, color=ACT, edgecolor='white', lw=.4)
        a.barh(y - h/2, ms, height=h, color=MOD, edgecolor='white', lw=.4)
        a.set_yticks(y); a.set_yticklabels(G15, fontsize=8.5); a.set_xlabel('Share of EPI population (%)')
        a.set_title(f'{P["name"]}: {ttl}', fontweight='bold', fontsize=10.5); a.grid(axis='x', alpha=.25); a.set_axisbelow(True)
        a.text(.98, .04, f'$r$ = {r:.3f}\nRMSE = {rmse:.2f}pp', transform=a.transAxes, ha='right', va='bottom', fontsize=9,
               bbox=dict(boxstyle='round,pad=0.4', fc='white', ec='#aaaaaa'))
        print(P['name'], ttl[:2], f'r={r:.3f} rmse={rmse:.2f}pp')
    # dependency ratio at fiscal year-ends (tick 4k)
    S['k'] = S['[step]'] // 4
    d = S[S['[step]'] % 4 == 0].groupby('k')[dep_col].agg(['mean', 'std'])
    fy = P['fy0'] + d.index.values
    rd = R['real epi dependency ratio']; ticks = np.where(rd.notna())[0] + 1
    real_fy = np.r_[P['fy0'], P['fy0'] + ticks // 4]
    real_dep = np.r_[real_start[10:].sum() / real_start[:10].sum(), rd.dropna().values]
    a = ax[row, 2]
    a.fill_between(fy, d['mean'] - d['std'], d['mean'] + d['std'], color=MOD, alpha=.18, label='Model ±1σ')
    a.plot(fy, d['mean'], color=MOD, lw=2.2, marker='o', ms=4.5, label='Model mean (100 runs)')
    a.plot(real_fy, real_dep, color=ACT, lw=2.2, ls='--', marker='s', ms=4.5, label='Actual (EPI population)')
    mm = d['mean'].reindex(real_fy - P['fy0']).values
    rC = np.corrcoef(mm, real_dep)[0, 1]; rmC = np.sqrt(np.mean((mm - real_dep) ** 2))
    a.text(.98, .04, f'$r$ = {rC:.3f}\nRMSE = {rmC:.4f}', transform=a.transAxes, ha='right', va='bottom', fontsize=9,
           bbox=dict(boxstyle='round,pad=0.4', fc='white', ec='#aaaaaa'))
    a.set_xlabel('Fiscal year-end'); a.set_ylabel('Old-age dependency ratio (65+ / under 65)')
    a.set_title(f'{P["name"]}: C. Old-age dependency ratio\n(fiscal year-ends)', fontweight='bold', fontsize=10.5)
    a.legend(loc='upper left', frameon=False, fontsize=8.5); a.grid(alpha=.25)
    print(P['name'], 'dep model', np.round(mm, 3), 'real', np.round(real_dep, 3), f'r={rC:.3f} rmse={rmC:.4f}')
fig.legend(handles=[Patch(fc=ACT, label='Actual (EPI population)'), Patch(fc=MOD, label='Model (100-run mean)')],
           loc='lower center', ncol=2, frameon=False, fontsize=10, bbox_to_anchor=(.34, -.01))
fig.suptitle('Demographic reproduction: model vs Employees’ Pension population', fontsize=12.5)
fig.tight_layout(rect=[0, .02, 1, .98]); fig.savefig(os.path.join(OUT, 'fig04_demographic_reproduction.png'), dpi=600, bbox_inches='tight', facecolor='white')

# ---- Figure 05: mortality (1994–2003 run, all households) ----
lt = pd.read_csv(os.path.join(EMP, 'real death prob.csv')); lt = lt[lt['country'] == 'Japan'].dropna(subset=['age'])
lt_d = {('100+' if k == '100-104' else k): float(v) for k, v in zip(lt['age'], lt['prob'])}
life = np.array([lt_d[g] for g in G18])
S = pd.read_csv(os.path.join(VAL, PER[0]['sim']), skiprows=6); S = S[S['[step]'] >= 1]
rows = []
for _, sub in S.groupby('[run number]'):
    pop = sub[all_cols].mean().values; dth = sub[death_cols].sum().values
    with np.errstate(divide='ignore', invalid='ignore'):
        q = np.where(pop > 0, dth / (pop * 40), np.nan)
    rows.append(1 - (1 - q) ** 4)
rows = np.array(rows); mm = np.nanmean(rows, 0); sd = np.nanstd(rows, 0)
ok = np.isfinite(mm)  # bins with no model population (100+) have no observed rate
r = np.corrcoef(life[ok], mm[ok])[0, 1]; rmse = np.sqrt(np.mean((life[ok] - mm[ok]) ** 2)); rel = np.mean(np.abs(mm[ok] - life[ok]) / life[ok] * 100)
print(f'mortality r={r:.4f} rmse={rmse:.4f} mean|rel err|={rel:.1f}%')
fig2, ax2 = plt.subplots(1, 2, figsize=(14, 5.4)); x = np.arange(18); w = .38
for i, a in enumerate(ax2):
    a.bar(x - w/2, life, width=w, color=ACT, edgecolor='white', lw=.4, label='Life table (Japan 1990–1999)')
    a.bar(x + w/2, np.maximum(mm, 1e-5), width=w, yerr=sd, capsize=2.5, color=MOD, edgecolor='white', lw=.4,
          error_kw={'elinewidth': .8, 'ecolor': '#333333'}, label='Model (100-run mean ±1σ)')
    a.set_xticks(x); a.set_xticklabels(G18, rotation=45, ha='right', fontsize=8.5); a.set_xlabel('Age group')
    a.grid(axis='y', alpha=.25); a.set_axisbelow(True)
    if i == 0:
        a.set_ylabel('Annual mortality probability'); a.set_title('A. Linear scale', fontweight='bold'); a.legend(loc='upper left', frameon=False, fontsize=9)
        a.text(.97, .97, f'$r$ = {r:.4f}\nRMSE = {rmse:.4f}\nMean |rel. err| = {rel:.1f}%', transform=a.transAxes, ha='right', va='top', fontsize=9,
               bbox=dict(boxstyle='round,pad=0.4', fc='white', ec='#aaaaaa'))
    else:
        a.set_yscale('log'); a.set_ylim(bottom=1e-4); a.set_ylabel('Annual mortality probability (log scale)'); a.set_title('B. Log scale', fontweight='bold')
fig2.suptitle('Mortality process validation: model output vs life table input (1994–2003)', fontsize=12.5)
fig2.tight_layout(); fig2.savefig(os.path.join(OUT, 'fig05_mortality_validation.png'), dpi=600, bbox_inches='tight', facecolor='white')
print('done')
