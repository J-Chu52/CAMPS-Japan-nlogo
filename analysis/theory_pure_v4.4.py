"""Theory-neutral structural check (main text Section 3.3; Supplementary Fig. S14).
Input : data/validation/theory_pure/p_0.csv ... p_9.csv (10 BehaviorSpace exports x 10 runs, 1,000 ticks)
Output: outputs/v4.4/theory_pure_regularities.png, theory_pure_stats.json
Okun, Beveridge and Phillips relations over ticks 401-1000 of 100 runs."""
import glob, json, os
import numpy as np, pandas as pd, matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy import stats
from scipy.optimize import curve_fit
from matplotlib.colors import LogNorm
from _paths import THEORY_DIR, OUT
c = ['[run number]', '[step]', 'delta-unemployment', 'gdp-growth', 'total-unemployment', 'vacancy-rate', 'inflation', 'bankruptcies-this-tick']
T = []
for f in sorted(glob.glob(os.path.join(THEORY_DIR, 'p_*.csv'))):
    t = pd.read_csv(f, skiprows=6, usecols=c)
    t['run'] = t['[run number]'] + 10 * int(os.path.basename(f).split('_')[1].split('.')[0]); T.append(t)
t = pd.concat(T); s = t[(t['[step]'] >= 401) & (t['[step]'] <= 1000)]
R = {'runs': int(t['run'].nunique()), 'observations': int(len(s)),
     'unemployment_mean': s['total-unemployment'].mean(), 'unemployment_sd': s['total-unemployment'].std(),
     'inflation_mean': s['inflation'].mean()}
fig, ax = plt.subplots(1, 3, figsize=(18, 5.6))
x, y = s['delta-unemployment'], s['gdp-growth']; r = stats.linregress(x, y)
R['okun'] = {'slope': r.slope, 'intercept': r.intercept, 'r': r.rvalue, 'p': r.pvalue}
hb = ax[0].hexbin(x, y, gridsize=60, cmap='YlGnBu_r', norm=LogNorm(), mincnt=1); xs = np.linspace(x.min(), x.max(), 50)
ax[0].plot(xs, r.intercept + r.slope * xs, 'r', lw=2, label=f'Fit: y = {r.slope:.4f}x {r.intercept:+.4f}')
ax[0].set_title("Okun's law"); ax[0].set_xlabel('Change in unemployment rate'); ax[0].set_ylabel('GDP growth'); ax[0].legend(fontsize=8); plt.colorbar(hb, ax=ax[0], label='Count')
x, y = s['total-unemployment'], s['vacancy-rate']; m = y > 0
p, _ = curve_fit(lambda u, a, b: a * np.exp(b * u), x[m], y[m], p0=(0.1, -50), maxfev=20000)
R['beveridge'] = {'a': p[0], 'b': p[1], 'spearman_rho': stats.spearmanr(x, y).correlation}
hb = ax[1].hexbin(x, y, gridsize=60, cmap='YlGnBu_r', norm=LogNorm(), mincnt=1); xs = np.linspace(x.min(), x.max(), 50)
ax[1].plot(xs, p[0] * np.exp(p[1] * xs), 'r', lw=2, label=f'Exp. fit: y = {p[0]:.4f}e^({p[1]:.2f}x)')
ax[1].set_title('Beveridge curve'); ax[1].set_xlabel('Unemployment rate'); ax[1].set_ylabel('Vacancy rate'); ax[1].legend(fontsize=8); plt.colorbar(hb, ax=ax[1], label='Count')
x, y = s['total-unemployment'], s['inflation']; r = stats.linregress(x, y)
R['phillips'] = {'slope': r.slope, 'intercept': r.intercept, 'r': r.rvalue, 'p': r.pvalue}
bins = pd.cut(s['total-unemployment'], [-1, 0.01, 0.02, 0.03, 1])
R['inflation_by_unemployment_bin_pct'] = {str(k): v * 100 for k, v in s.groupby(bins, observed=True)['inflation'].mean().items()}
hb = ax[2].hexbin(x, y, gridsize=60, cmap='YlGnBu_r', norm=LogNorm(), mincnt=1); xs = np.linspace(x.min(), x.max(), 50)
ax[2].plot(xs, r.intercept + r.slope * xs, 'r', lw=2, label=f'Fit: y = {r.slope:.4f}x {r.intercept:+.4f}')
ax[2].set_title('Phillips curve'); ax[2].set_xlabel('Unemployment rate'); ax[2].set_ylabel('Inflation rate'); ax[2].legend(fontsize=8); plt.colorbar(hb, ax=ax[2], label='Count')
fig.suptitle(f'Theory-neutral long run: {R["runs"]} runs, ticks 401-1000')
fig.tight_layout(rect=[0, 0, 1, .93]); fig.savefig(os.path.join(OUT, 'theory_pure_regularities.png'), dpi=200, bbox_inches='tight', facecolor='white')
json.dump(R, open(os.path.join(OUT, 'theory_pure_stats.json'), 'w'), indent=1, default=float)
print(json.dumps(R, indent=1, default=float))
