import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
from matplotlib.colors import TwoSlopeNorm
from scipy import stats
import os
import warnings
warnings.filterwarnings('ignore')

# ============================================================
# 配置 (2009-2018)
# ============================================================
REPO_DIR  = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR  = os.path.join(REPO_DIR, 'data', 'validation')
EMP_DIR   = os.path.join(REPO_DIR, 'data', 'empirical')
OAT_DIR   = os.path.join(REPO_DIR, 'data', 'sensitivity_oat')
OUT_DIR   = os.path.join(REPO_DIR, 'outputs')
os.makedirs(OUT_DIR, exist_ok=True)

SIM_PATH  = os.path.join(DATA_DIR, '2009-2018-table.csv')
REAL_PATH = os.path.join(EMP_DIR, 'real-data2.csv')
EXP_NAME  = '2009-2018'
START_YEAR = 2009

QUARTERLY_BURNIN = 2    # 跳过tick 1-2 (初始化噪声)
QUARTERLY_LAG    = 0
PENSION_LAG      = 0    # no lag
N_RUNS = 100

# 平滑设置:对季度高频变量(GDP, Inflation, Unemployment)做4Q MA
SMOOTH_WINDOW = 4

# 消费税上调时点: 2014年4月 (8%消费税,Abe政府第一次上调)
TAX_HIKE_QUARTER = '2014Q2'
TAX_HIKE_LABEL   = 'Tax hike\n5% → 8%'

# ============================================================
# 1. 读取 baseline
# ============================================================
df = pd.read_csv(SIM_PATH, skiprows=6)
real = pd.read_csv(REAL_PATH)

COL = {
    'run':       '[run number]',
    'step':      '[step]',
    'unemp':     'total-unemployment',
    'delta':     'delta-unemployment',
    'young':     'young-unemployment',
    'old':       'old-unemployment',
    'infl':      'Inflation',
    'vacancy':   'vacancy-rate',
    'gdp':       'gdp-growth',
    'loan':      'loan-index',
    'bankrupt':  'bankruptcies-this-tick',
    'pension_g': 'annual-pension-growth',
    'leverage':  'median [leverage] of firms',
}

df = df[df[COL['step']] <= 40].copy()

sim = df.groupby(COL['step']).agg(
    unemp_m=(COL['unemp'],'mean'), unemp_s=(COL['unemp'],'std'),
    young_m=(COL['young'],'mean'), young_s=(COL['young'],'std'),
    old_m  =(COL['old'],'mean'),   old_s  =(COL['old'],'std'),
    infl_m =(COL['infl'],'mean'),  infl_s =(COL['infl'],'std'),
    gdp_m  =(COL['gdp'],'mean'),   gdp_s  =(COL['gdp'],'std'),
    loan_m =(COL['loan'],'mean'),  loan_s =(COL['loan'],'std'),
    bank_m =(COL['bankrupt'],'mean'), bank_s=(COL['bankrupt'],'std'),
    lev_m  =(COL['leverage'],'mean'), lev_s =(COL['leverage'],'std'),
    pen_m  =(COL['pension_g'],'mean'), pen_s=(COL['pension_g'],'std'),
).reset_index()

steps = sim[COL['step']].values

# ============================================================
# 1.5 平滑函数
# ============================================================
def smooth_per_run(df_long, col_name, window=4):
    """
    对每个run分别做rolling mean,再聚合(mean/std across runs)。
    这样SD带反映的是"平滑后路径之间"的离散度,
    而不是用平滑只搞均值线、SD不变那种伪造的"窄SD带"。
    """
    pivot = df_long.pivot(index=COL['step'], columns=COL['run'], values=col_name)
    smoothed = pivot.rolling(window=window, min_periods=1).mean()
    return smoothed.mean(axis=1).values, smoothed.std(axis=1).values

def smooth_series(arr, window=4):
    return pd.Series(arr).rolling(window=window, min_periods=1).mean().values

# ============================================================
# 2. 数据对齐
# ============================================================
bi  = QUARTERLY_BURNIN
lag = QUARTERLY_LAG

s_start = bi; s_end = 40
r_start = s_start + lag; r_end = s_end + lag
if r_start < 0: s_start += (-r_start); r_start = 0
if r_end > 40:  s_end -= (r_end - 40); r_end = 40

nq = s_end - s_start
q_sim_sl  = slice(s_start, s_start + nq)
q_real_sl = slice(r_start, r_start + nq)

q_labels = []
for i in range(r_start, r_start + nq):
    y = START_YEAR + i // 4
    q = i % 4 + 1
    q_labels.append(f'{y}Q{q}')

# --- 原始(raw)序列 ---
q_sim_unemp   = sim['unemp_m'].values[q_sim_sl]
q_sim_unemp_s = sim['unemp_s'].values[q_sim_sl]
q_real_unemp  = real['real unemployment'].values[q_real_sl]

q_sim_infl_raw   = sim['infl_m'].values[q_sim_sl]
q_sim_infl_raw_s = sim['infl_s'].values[q_sim_sl]
q_real_infl_raw  = real['real inflation'].values[q_real_sl]

q_sim_gdp_raw    = sim['gdp_m'].values[q_sim_sl]
q_sim_gdp_raw_s  = sim['gdp_s'].values[q_sim_sl]
q_real_gdp_raw   = real['real rgdp growth'].values[q_real_sl]

# --- 4Q MA 平滑序列 (per-run smoothing) ---
gdp_sm_m, gdp_sm_s   = smooth_per_run(df, COL['gdp'],  window=SMOOTH_WINDOW)
infl_sm_m, infl_sm_s = smooth_per_run(df, COL['infl'], window=SMOOTH_WINDOW)
unemp_sm_m, unemp_sm_s = smooth_per_run(df, COL['unemp'], window=SMOOTH_WINDOW)

q_sim_gdp_sm    = gdp_sm_m[q_sim_sl]
q_sim_gdp_sm_s  = gdp_sm_s[q_sim_sl]
q_sim_infl_sm   = infl_sm_m[q_sim_sl]
q_sim_infl_sm_s = infl_sm_s[q_sim_sl]
q_sim_unemp_sm   = unemp_sm_m[q_sim_sl]
q_sim_unemp_sm_s = unemp_sm_s[q_sim_sl]

q_real_gdp_sm  = smooth_series(real['real rgdp growth'].values, SMOOTH_WINDOW)[q_real_sl]
q_real_infl_sm = smooth_series(real['real inflation'].values, SMOOTH_WINDOW)[q_real_sl]
q_real_unemp_sm = smooth_series(real['real unemployment'].values, SMOOTH_WINDOW)[q_real_sl]

# Pension 对齐: no lag, 2010-2017 (drop 2009 and 2018)
pension_steps_idx = [3, 7, 11, 15, 19, 23, 27, 31, 35, 39]
sim_pen_all_m = sim['pen_m'].values[pension_steps_idx]
sim_pen_all_s = sim['pen_s'].values[pension_steps_idx]
real_pen_all  = real['real pension growth'].dropna().values

pen_sim   = sim_pen_all_m[1:9]
pen_sim_s = sim_pen_all_s[1:9]
pen_real  = real_pen_all[1:9]
n_pen     = 8
pen_real_years = list(range(START_YEAR + 1, START_YEAR + 9))  # 2010-2017
pen_labels     = [str(y) for y in pen_real_years]

print(f'Quarterly: burn-in={bi}, lag={lag}, N={nq} points')
print(f'  range: {q_labels[0]} - {q_labels[-1]}')
print(f'Pension: no lag, {pen_real_years[0]}-{pen_real_years[-1]}, N={n_pen} points')
print(f'Smoothing: 4Q MA applied to GDP, Inflation & Unemployment (per-run, then aggregated)')

# ============================================================
# 波动率对比(平滑前后 / sim vs real)
# ============================================================
print('\n--- Volatility comparison (σ) ---')
print(f'{"Variable":<15}{"Real raw":>12}{"Sim raw":>12}{"Real 4QMA":>12}{"Sim 4QMA":>12}{"Sim/Real raw":>14}{"Sim/Real MA":>14}')
for name, rraw, sraw, rsm, ssm in [
    ('GDP',          q_real_gdp_raw, q_sim_gdp_raw, q_real_gdp_sm, q_sim_gdp_sm),
    ('Inflation',    q_real_infl_raw, q_sim_infl_raw, q_real_infl_sm, q_sim_infl_sm),
    ('Unemployment', q_real_unemp, q_sim_unemp, q_real_unemp_sm, q_sim_unemp_sm),
]:
    rraw_sd = np.std(rraw); sraw_sd = np.std(sraw)
    rsm_sd  = np.std(rsm);  ssm_sd  = np.std(ssm)
    ratio_raw = sraw_sd/rraw_sd if rraw_sd > 0 else np.nan
    ratio_ma  = ssm_sd/rsm_sd if rsm_sd > 0 else np.nan
    print(f'{name:<15}{rraw_sd:>12.5f}{sraw_sd:>12.5f}{rsm_sd:>12.5f}{ssm_sd:>12.5f}'
          f'{ratio_raw:>14.2f}{ratio_ma:>14.2f}')

# ============================================================
# 3. 绘图样式
# ============================================================
plt.rcParams.update({
    'font.family': 'DejaVu Sans', 'font.size': 11.5,
    'axes.titlesize': 13.5, 'axes.labelsize': 12,
    'xtick.labelsize': 10.5, 'ytick.labelsize': 10.5,
    'legend.fontsize': 10.5,
    'axes.linewidth': 0.8, 'axes.spines.top': False, 'axes.spines.right': False,
    'xtick.direction': 'out', 'ytick.direction': 'out',
})

SIM_C  = '#2C7BB6'
REAL_C = '#D7191C'
LW     = 2.0
FALPHA = 0.15
DCMAP  = 'YlGnBu_r'
HG     = 45

def band(ax, x, m, s, c):
    ax.fill_between(x, m - s, m + s, color=c, alpha=FALPHA)

# ============================================================
# 图2 (主图): 模拟vs真实 四联图 — GDP/Inflation/Unemployment 用 4Q MA
# ============================================================
print('\n--- 图2: 模拟 vs 真实 四联图 (季度变量: 4Q MA) ---')
fig2, axs2 = plt.subplots(2, 2, figsize=(15, 10.5))
fig2.suptitle(
    f'Simulated vs. Real — Japan {START_YEAR}–{START_YEAR+9}'
    f'\n(burn-in = {bi} ticks; GDP, Inflation & Unemployment: 4-quarter moving average; pension: no lag, {pen_real_years[0]}–{pen_real_years[-1]})',
    fontsize=13, fontweight='bold', y=0.99)

x_q = np.arange(nq)
tick_pos = np.arange(0, nq, 4)

# GDP Growth (4Q MA)
ax = axs2[0, 0]
band(ax, x_q, q_sim_gdp_sm, q_sim_gdp_sm_s, SIM_C)
ax.plot(x_q, q_real_gdp_raw, color=REAL_C, lw=1.0, ls='-', alpha=0.35,
        label='Real (raw)')
ax.plot(x_q, q_sim_gdp_sm, color=SIM_C, lw=LW, label='Simulated (4Q MA, mean ± SD)')
ax.plot(x_q, q_real_gdp_sm, color=REAL_C, lw=LW, ls='--', marker='o', ms=3.5,
        label='Real (4Q MA)')
ax.axhline(0, color='gray', lw=0.6, ls=':', alpha=0.6)
gdp_ylim = (
    min(np.min(q_sim_gdp_raw - q_sim_gdp_raw_s), np.min(q_real_gdp_raw)) * 1.1,
    max(np.max(q_sim_gdp_raw + q_sim_gdp_raw_s), np.max(q_real_gdp_raw)) * 1.1,
)
ax.set_ylim(gdp_ylim)
ax.set_ylabel('Growth Rate'); ax.set_title('GDP Growth (4Q MA)', fontweight='bold')
ax.legend(fontsize=10.5, framealpha=0.9, edgecolor='#CCC', loc='upper right')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(tick_pos)
ax.set_xticklabels([q_labels[i] for i in tick_pos], rotation=45, ha='right')

# Inflation (4Q MA) - 加上 2014Q2 消费税上调与走势标注
ax = axs2[0, 1]
band(ax, x_q, q_sim_infl_sm, q_sim_infl_sm_s, SIM_C)
ax.plot(x_q, q_real_infl_raw, color=REAL_C, lw=1.0, ls='-', alpha=0.35,
        label='Real (raw)')
ax.plot(x_q, q_sim_infl_sm, color=SIM_C, lw=LW, label='Simulated (4Q MA, mean ± SD)')
ax.plot(x_q, q_real_infl_sm, color=REAL_C, lw=LW, ls='--', marker='o', ms=3.5,
        label='Real (4Q MA)')
ax.axhline(0, color='gray', lw=0.6, ls=':', alpha=0.6)

# 适度调宽y轴空间便于展示标注
infl_ylim = (-0.012, 0.026)
ax.set_ylim(infl_ylim)

# 标注1: 2014Q2 消费税从5%上调到8% (Abe政府,2014年4月)
try:
    tax_idx = q_labels.index(TAX_HIKE_QUARTER)
    ax.axvline(tax_idx, color='#444444', lw=1.2, ls='--', alpha=0.8, zorder=1)
    ax.text(tax_idx + 0.35, 0.021,
            'Tax hike (2014Q2)\n5% → 8%',
            fontsize=11, fontweight='bold', color='#222222', ha='left', va='top',
            bbox=dict(boxstyle='round,pad=0.35', facecolor='#FFFFF0',
                      edgecolor='#888888', linewidth=0.8, alpha=0.9))
except ValueError:
    pass

# 标注2: 紧贴真实曲线标注日元贬值与输入型通胀
ax.annotate('Yen depreciation (2013Q2–)\nImported inflation',
            xy=(28, 0.0018), xytext=(22, 0.0095),
            fontsize=11, fontweight='bold', color='#B22222',
            bbox=dict(boxstyle='round,pad=0.35', facecolor='#FFF8F8', edgecolor='#B22222', linewidth=0.8, alpha=0.9),
            arrowprops=dict(arrowstyle='->', color='#B22222', lw=1.4, connectionstyle='arc3,rad=-0.1'))

ax.set_ylabel('Inflation Rate'); ax.set_title('Inflation (4Q MA)', fontweight='bold')
ax.legend(fontsize=11, framealpha=0.9, edgecolor='#CCC', loc='upper left')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(tick_pos)
ax.set_xticklabels([q_labels[i] for i in tick_pos], rotation=45, ha='right')

# Pension (no lag, 不平滑——已是年度数据)
ax = axs2[1, 0]
x_pen = np.arange(n_pen)
band(ax, x_pen, pen_sim, pen_sim_s, SIM_C)
ax.plot(x_pen, pen_sim, color=SIM_C, lw=LW, marker='s', ms=6,
        label='Simulated (no lag)')
ax.plot(x_pen, pen_real, color=REAL_C, lw=LW, ls='--', marker='o', ms=6, label='Real')
ax.axhline(0, color='gray', lw=0.6, ls=':', alpha=0.6)
ax.set_ylim(-0.08, 0.20)

# Baby-boomer retirement wave (2007–2012). The window opens in FY2010, so the
# in-window part is FY2010–2012. The band runs from the left edge of the axis to
# show that the wave began before the window, and a span bracket labels the whole
# band instead of an arrow pointing at a single year (same as make_high_contrast_plots.py).
BB_FILL, BB_EDGE, BB_TEXT = '#F4C77E', '#B7791F', '#6B4100'
ax.set_xlim(-0.5, n_pen - 0.5)
ax.axvspan(-0.5, 2.5, facecolor=BB_FILL, alpha=0.40, edgecolor='none', zorder=0)
ax.axvline(2.5, color=BB_EDGE, lw=1.3, ls='--', zorder=1)
ax.annotate('', xy=(-0.45, 0.128), xytext=(2.45, 0.128),
            arrowprops=dict(arrowstyle='<->', color=BB_EDGE, lw=1.6, shrinkA=0, shrinkB=0), zorder=4)
ax.text(1.0, 0.136, 'Baby-boomer\nretirement wave, 2007–2012\n(special benefits, ages 60–64)',
        ha='center', va='bottom', fontsize=9.8, fontweight='bold', color=BB_TEXT, linespacing=1.15,
        bbox=dict(boxstyle='round,pad=0.35', facecolor='#FFFFFF', edgecolor=BB_EDGE, linewidth=1.1, alpha=0.95),
        zorder=5)

ax.set_ylabel('Annual Growth Rate'); ax.set_title('Pension Fund Growth', fontweight='bold')
ax.legend(fontsize=11, framealpha=0.9, edgecolor='#CCC', loc='upper right')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(x_pen); ax.set_xticklabels(pen_labels)

# Unemployment (4Q MA - 与GDP/Inflation方法论一致)
ax = axs2[1, 1]
band(ax, x_q, q_sim_unemp_sm, q_sim_unemp_sm_s, SIM_C)
ax.plot(x_q, q_sim_unemp, color=SIM_C, lw=1.0, ls='-', alpha=0.35,
        label='Simulated (raw)')
ax.plot(x_q, q_sim_unemp_sm, color=SIM_C, lw=LW, label='Simulated (4Q MA, mean ± SD)')
ax.plot(x_q, q_real_unemp, color=REAL_C, lw=LW, ls='--', marker='o', ms=3.5,
        label='Real')
unemp_ylim = (0.005, 0.026)
ax.set_ylim(unemp_ylim)
ax.set_ylabel('Rate'); ax.set_title('Total Unemployment Rate (4Q MA)', fontweight='bold')
ax.legend(fontsize=10.5, framealpha=0.9, edgecolor='#CCC', loc='upper right')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(tick_pos)
ax.set_xticklabels([q_labels[i] for i in tick_pos], rotation=45, ha='right')

fig2.tight_layout()
fig2.savefig(f'{OUT_DIR}/fig09_outofsample_fit_2009-2018.png', dpi=600, bbox_inches='tight')
print('✓ 图2 (主图, 4Q MA)')

# ============================================================
# 图2附录: 原始未平滑版本 (备查)
# ============================================================
print('\n--- 图2附录: 原始未平滑版本 ---')
fig2r, axs2r = plt.subplots(2, 2, figsize=(15, 10.5))
fig2r.suptitle(
    f'Simulated vs. Real (Raw, Unsmoothed) — Japan {START_YEAR}–{START_YEAR+9}'
    f'\n(burn-in = {bi} ticks; pension: no lag, {pen_real_years[0]}–{pen_real_years[-1]}) — Appendix / Robustness',
    fontsize=13, fontweight='bold', y=0.99)

# GDP raw
ax = axs2r[0, 0]
band(ax, x_q, q_sim_gdp_raw, q_sim_gdp_raw_s, SIM_C)
ax.plot(x_q, q_sim_gdp_raw, color=SIM_C, lw=LW, label='Simulated (mean ± SD)')
ax.plot(x_q, q_real_gdp_raw, color=REAL_C, lw=LW, ls='--', marker='o', ms=3.5, label='Real')
ax.axhline(0, color='gray', lw=0.6, ls=':', alpha=0.6)
ax.set_ylabel('Growth Rate'); ax.set_title('GDP Growth (raw)', fontweight='bold')
ax.legend(fontsize=10.5, framealpha=0.9, edgecolor='#CCC', loc='upper right')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(tick_pos)
ax.set_xticklabels([q_labels[i] for i in tick_pos], rotation=45, ha='right')

# Inflation raw
ax = axs2r[0, 1]
band(ax, x_q, q_sim_infl_raw, q_sim_infl_raw_s, SIM_C)
ax.plot(x_q, q_sim_infl_raw, color=SIM_C, lw=LW, label='Simulated (mean ± SD)')
ax.plot(x_q, q_real_infl_raw, color=REAL_C, lw=LW, ls='--', marker='o', ms=3.5, label='Real')
ax.axhline(0, color='gray', lw=0.6, ls=':', alpha=0.6)
ax.set_ylim(-0.015, 0.028)

try:
    tax_idx = q_labels.index(TAX_HIKE_QUARTER)
    ax.axvline(tax_idx, color='#444444', lw=1.2, ls='--', alpha=0.8, zorder=1)
    ax.text(tax_idx + 0.35, 0.023,
            'Tax hike (2014Q2)\n5% → 8%',
            fontsize=10, fontweight='bold', color='#222222', ha='left', va='top',
            bbox=dict(boxstyle='round,pad=0.35', facecolor='#FFFFF0',
                      edgecolor='#888888', linewidth=0.8, alpha=0.9))
except ValueError:
    pass

ax.text(20, -0.010,
        'Post-2013 divergence:\nImported cost-push (yen dep. >50%)\nabsent in closed economy',
        fontsize=9.5, color='#333333', ha='left', va='top',
        bbox=dict(boxstyle='round,pad=0.35', facecolor='#F7F9FB',
                  edgecolor='#888888', linewidth=0.8, alpha=0.9))

ax.set_ylabel('Inflation Rate'); ax.set_title('Inflation (raw)', fontweight='bold')
ax.legend(fontsize=10.5, framealpha=0.9, edgecolor='#CCC', loc='upper left')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(tick_pos)
ax.set_xticklabels([q_labels[i] for i in tick_pos], rotation=45, ha='right')

# Pension (同主图)
ax = axs2r[1, 0]
band(ax, x_pen, pen_sim, pen_sim_s, SIM_C)
ax.plot(x_pen, pen_sim, color=SIM_C, lw=LW, marker='s', ms=6, label='Simulated (no lag)')
ax.plot(x_pen, pen_real, color=REAL_C, lw=LW, ls='--', marker='o', ms=6, label='Real')
ax.axhline(0, color='gray', lw=0.6, ls=':', alpha=0.6)
ax.set_ylim(-0.08, 0.20)
ax.text(0.1, 0.185,
        '2009–2012 gap:\nTransitional 60–64 "special payment"\ncashflow drain (~4%/yr) absent in 65y baseline',
        fontsize=9.5, color='#333333', ha='left', va='top',
        bbox=dict(boxstyle='round,pad=0.35', facecolor='#F7F9FB',
                  edgecolor='#888888', linewidth=0.8, alpha=0.9))
ax.set_ylabel('Annual Growth Rate'); ax.set_title('Pension Fund Growth', fontweight='bold')
ax.legend(fontsize=10.5, framealpha=0.9, edgecolor='#CCC', loc='lower right')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(x_pen); ax.set_xticklabels(pen_labels)

# Unemployment raw
ax = axs2r[1, 1]
band(ax, x_q, q_sim_unemp, q_sim_unemp_s, SIM_C)
ax.plot(x_q, q_sim_unemp, color=SIM_C, lw=LW, label='Simulated (mean ± SD)')
ax.plot(x_q, q_real_unemp, color=REAL_C, lw=LW, ls='--', marker='o', ms=3.5, label='Real')
ax.set_ylim(0.005, 0.026)
ax.set_ylabel('Rate'); ax.set_title('Total Unemployment Rate (raw)', fontweight='bold')
ax.legend(fontsize=10.5, framealpha=0.9, edgecolor='#CCC', loc='upper right')
ax.grid(True, alpha=0.2, ls='--')
ax.set_xticks(tick_pos)
ax.set_xticklabels([q_labels[i] for i in tick_pos], rotation=45, ha='right')

fig2r.tight_layout()
fig2r.savefig(f'{OUT_DIR}/si_fig09_outofsample_fit_raw.png', dpi=600, bbox_inches='tight')
print('✓ 图2附录 (raw, 备查)')

# ============================================================
# 图3: 金融指标三联图
# ============================================================
print('\n--- 图3: 金融三联图 ---')
fig3, axs3 = plt.subplots(1, 3, figsize=(15, 4.5))
fig3.suptitle(
    f'Financial Indicators: Mean of {N_RUNS} Simulations — Japan {START_YEAR}–{START_YEAR+9}',
    fontsize=11, fontweight='bold', y=1.02)

fin_cfg = [
    ('loan_m', 'loan_s', 'Loan Index (relative to initial)'),
    ('bank_m', 'bank_s', 'Bankruptcies per Tick'),
    ('lev_m',  'lev_s',  'Median Leverage (Debt / Equity)'),
]
for ax, (sm, ss, title) in zip(axs3, fin_cfg):
    band(ax, steps, sim[sm].values, sim[ss].values, SIM_C)
    ax.plot(steps, sim[sm].values, color=SIM_C, lw=LW, label='Mean ± SD')
    ax.set_xlabel('Tick (quarter)'); ax.set_ylabel(title.split('(')[0].strip())
    ax.set_title(title, fontweight='bold')
    ax.legend(fontsize=8, framealpha=0.9, edgecolor='#CCC')
    ax.grid(True, alpha=0.2, ls='--')

fig3.tight_layout()
fig3.savefig(f'{OUT_DIR}/si_financial_2009-2018.png', dpi=600, bbox_inches='tight')
print('✓ 图3')

# ============================================================
# 4. 拟合统计表 (raw + 4Q MA 对比, 含 p 值)
# ============================================================
print('\n--- 拟合统计 ---')

def theil_u(sv, rv):
    sv = np.asarray(sv, dtype=float); rv = np.asarray(rv, dtype=float)
    num = np.sqrt(np.mean((sv - rv) ** 2))
    den = np.sqrt(np.mean(sv ** 2)) + np.sqrt(np.mean(rv ** 2))
    return num / den if den > 0 else np.nan

def fit_stats(sv, rv, label):
    """返回一行统计: RMSE, MAE, Pearson r (+p), Spearman ρ (+p), Theil U, σ_sim, σ_real, σ_ratio, n"""
    sv = np.asarray(sv, dtype=float); rv = np.asarray(rv, dtype=float)
    n = len(sv)
    rmse = np.sqrt(np.mean((sv - rv) ** 2))
    mae  = np.mean(np.abs(sv - rv))
    if np.std(sv) > 0 and np.std(rv) > 0:
        r, r_p = stats.pearsonr(sv, rv)
        rho, rho_p = stats.spearmanr(sv, rv)
    else:
        r = r_p = rho = rho_p = np.nan
    u = theil_u(sv, rv)
    s_sim, s_real = np.std(sv), np.std(rv)

    def stars(p):
        if np.isnan(p): return ''
        if p < 0.001: return '***'
        if p < 0.01:  return '**'
        if p < 0.05:  return '*'
        return ''

    return {
        'Variable': label,
        'n': n,
        'RMSE': f'{rmse:.5f}',
        'MAE':  f'{mae:.5f}',
        'Pearson r': f'{r:+.3f}{stars(r_p)}',
        'Pearson p': f'{r_p:.4f}',
        'Spearman ρ': f'{rho:+.3f}{stars(rho_p)}',
        'Spearman p': f'{rho_p:.4f}',
        'Theil U': f'{u:.3f}',
        'σ_sim':  f'{s_sim:.5f}',
        'σ_real': f'{s_real:.5f}',
        'σ_sim/σ_real': f'{s_sim/s_real:.2f}' if s_real > 0 else 'NA',
    }

fit_rows = []
# Raw
fit_rows.append(fit_stats(q_sim_gdp_raw,  q_real_gdp_raw,  'GDP (raw)'))
fit_rows.append(fit_stats(q_sim_infl_raw, q_real_infl_raw, 'Inflation (raw)'))
fit_rows.append(fit_stats(q_sim_unemp,    q_real_unemp,    'Unemployment (raw)'))
# Smoothed (4Q MA)
fit_rows.append(fit_stats(q_sim_gdp_sm,   q_real_gdp_sm,   'GDP (4Q MA)'))
fit_rows.append(fit_stats(q_sim_infl_sm,  q_real_infl_sm,  'Inflation (4Q MA)'))
fit_rows.append(fit_stats(q_sim_unemp_sm, q_real_unemp_sm, 'Unemployment (4Q MA)'))
# Annual
fit_rows.append(fit_stats(pen_sim,        pen_real,        'Pension (annual)'))

fit_table = pd.DataFrame(fit_rows)
fit_table.to_csv(f'{OUT_DIR}/tab12_fit_stats_2009-2018.csv', index=False, encoding='utf-8-sig')
print('\nFit statistics:')
print(fit_table.to_string(index=False))
print('\n显著性: * p<0.05, ** p<0.01, *** p<0.001')

# plt.show()
print('\n全部完成!')
