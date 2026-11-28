# CAMPS-Japan v4.4: model, data and replication code

Code and data accompanying the manuscript "Which policies could have improved Japan's Lost Decade? An agent-based policy-feasibility analysis". It contains the model, the empirical inputs, every simulation export behind the reported results, and the scripts that regenerate the figures and tables from those exports.

## Quick start

```
pip install -r requirements.txt
bash run_all.sh          # about two minutes; unpacks data/validation/ on the first run
bash run_all.sh --list   # what each analysis produces
```

Outputs are written to `outputs/` and `outputs/v4.4/`, logs to `logs/`. Python 3 with numpy, pandas, scipy and matplotlib is sufficient; NetLogo is needed only to re-run the simulations.

Re-running the stochastic model gives a different Monte Carlo realisation, so an independent re-run reproduces the reported statistics within Monte Carlo error rather than digit for digit. Running the scripts on the deposited exports reproduces the reported numbers exactly.

## Contents

| Path | Content |
|---|---|
| `model/CAMPS-Japan_v4.4.nlogo` | The model (NetLogo 6.4.0). Historical windows: `run-mode` = "historical (40 ticks)", `simulation-period` = "1994-2003" or "2009-2018". The theory-neutral design is selected by `theory-neutral-mode?`. Parameters commented "sensitivity only" keep their baseline values (shift 0, scale 1) except in the experiments that vary them. |
| `simulations/behaviorspace_experiments_v4.4.xml` | Definitions of all 226 BehaviorSpace experiments behind the exports in `data/validation/`. |
| `simulations/run_experiments.sh` | Runs one experiment headless (`NETLOGO_HOME` must point to NetLogo 6.4.0). |
| `data/empirical/` | Empirical inputs and validation targets: `real-data1.csv` (1994–2003) and `real-data2.csv` (2009–2018) contain the observed series, the EPI age structure and the dependency ratio; `population1994.csv` the 1994 populations used in the demographic counterfactual; `real death prob.csv` the mortality schedules; `consumption_tax_wedge.csv`; `kosei_insured_population_1994_2009.xlsx`; `Japan_1994_2018_data_collection_EN.xlsx` documents every input series and its source. |
| `data/validation/` | Simulation exports (BehaviorSpace tables, gzip-compressed): historical windows (100 runs each), demographic validation, theory-neutral long run (100 runs × 1,000 ticks), demographic counterfactual (6 populations × 100 runs), population scaling, one-at-a-time sensitivity (`sensitivity_oat/`, 26 parameters × 4 levels + baseline, 100 runs each) and the five-factor experiment (`factorial_v4.4/`, 243 cells × 30 runs). |
| `analysis/` | Analysis scripts, listed below. |

## Scripts and the results they reproduce

| Script | Reproduces |
|---|---|
| `validate_1994-2003_smoothed.py` | Figure 3(a); in-sample rows of Table 3 (`outputs/tab10_fit_stats_1994-2003.csv`, rows "4Q MA" and "annual") |
| `validate_2009-2018_smoothed_.py` | Figure 3(b); out-of-sample rows of Table 3 (`outputs/tab12_fit_stats_2009-2018.csv`) |
| `demographic_validation.py` | Demographic reproduction and mortality validation (Supplementary Note 4) |
| `theory_pure_v4.4.py` | Okun, Beveridge and Phillips statistics in the theory-neutral design (Section 3.3; Supplementary Fig. S14) |
| `plot_olg_results_fixed.py` | Demographic counterfactual (Figure 4) |
| `scaling.py` | Population-scaling experiment (Section 3.5; Supplementary Note 4) |
| `figure2_checks_v4.4.py` | Figure 2: theory-neutral regularities (a–c) and population scaling (d–e) |
| `oat_v4.4.py` | One-at-a-time sensitivity: Figure 5, Cohen's d level and RMSE effects (`outputs/v4.4/oat_effect_sizes.csv`, tested levels in `oat_levels.csv`) |
| `factorial_v4.4.py` | Five-factor experiment: run-level outcomes, cell means, two-way ANOVA (eta-squared), the 34 feasible combinations, Table 4, Figures 6–7 |

Definitions used throughout: unemployment, GDP growth and inflation are four-quarter moving averages after a two-tick burn-in (ticks 3–40, 38 quarterly observations); pension-fund growth is annual, 1995–2002 or 2010–2017; inflation volatility is the standard deviation of quarterly inflation over ticks 3–40. Simulated unemployment is compared with the basic-allowance beneficiary rate of covered employees.

## Licence

The code is released under the MIT licence (`LICENSE`). The empirical inputs are compiled from public statistics whose sources are listed in `Japan_1994_2018_data_collection_EN.xlsx` and in the Supplementary Information.
