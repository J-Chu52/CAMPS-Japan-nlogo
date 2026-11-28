#!/usr/bin/env bash
# =============================================================================
# CAMPS-Japan v4.4 - regenerate the figures and tables of the manuscript and
# Supplementary Information from the deposited simulation exports.
#
#   bash run_all.sh            unpack the exports (first run only) and run every analysis
#   bash run_all.sh --list     list the analyses and what each produces
#
# Reads   data/empirical/ and data/validation/
# Writes  outputs/ and outputs/v4.4/ (and logs/)
# Requires Python 3 with numpy, pandas, scipy and matplotlib (see requirements.txt).
# NetLogo is needed only to re-run the simulations themselves (model/CAMPS-Japan_v4.4.nlogo,
# NetLogo 6.4.0, BehaviorSpace); see README.md.
# =============================================================================
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO"
export MPLBACKEND=Agg PYTHONWARNINGS=ignore
JOBS=(
"validate_1994-2003_smoothed.py|In-sample fit 1994-2003: Figure 3(a), Table 3 (in-sample rows), Supplementary fit and financial figures"
"validate_2009-2018_smoothed_.py|Out-of-sample fit 2009-2018: Figure 3(b), Table 3 (out-of-sample rows), Supplementary fit figures"
"demographic_validation.py|Demographic reproduction and mortality validation (Supplementary Note 4)"
"theory_pure_v4.4.py|Theory-neutral Okun, Beveridge and Phillips statistics (Section 3.3; Supplementary Fig. S14)"
"plot_olg_results_fixed.py|Demographic counterfactual (Figure 4; Supplementary Note 4)"
"scaling.py|Population-scaling experiment (Section 3.5; Supplementary Note 4)"
"figure2_checks_v4.4.py|Figure 2: theory-neutral regularities and population scaling"
"oat_v4.4.py|One-at-a-time sensitivity: Figure 5, effect-size tables (Table 5; Supplementary Tables S12-S13)"
"factorial_v4.4.py|Five-factor experiment: Table 4, Figures 6-7, interaction eta-squared (Supplementary Fig. S26)"
)
if [ "${1:-}" = "--list" ]; then for j in "${JOBS[@]}"; do echo "  analysis/${j%%|*}  ->  ${j#*|}"; done; exit 0; fi
mkdir -p outputs/v4.4 logs
# ---- unpack the deposited exports (first run only) ----
for gz in data/validation/*.csv.gz; do [ -f "${gz%.gz}" ] || gunzip -k "$gz"; done
[ -d data/validation/theory_pure ] || { mkdir -p data/validation/theory_pure && tar xzf data/validation/theory_pure_N100_tables.tar.gz -C data/validation/theory_pure; }
[ -d data/validation/factorial_v4.4/fac ] || tar xzf data/validation/factorial_v4.4/factorial_v4.4_1994-2003_tables.tar.gz -C data/validation/factorial_v4.4
[ -d data/validation/sensitivity_oat/oat ] || tar xzf data/validation/sensitivity_oat/oat_v4.4_1994-2003_tables.tar.gz -C data/validation/sensitivity_oat
FAIL=0
for j in "${JOBS[@]}"; do
  s="${j%%|*}"; echo "== $s"
  if (cd analysis && python3 "$s" > "../logs/${s%.py}.log" 2>&1); then echo "   ok  (log: logs/${s%.py}.log)"; else echo "   FAILED (see logs/${s%.py}.log)"; FAIL=1; fi
done
[ $FAIL -eq 0 ] && echo "All analyses completed. Outputs are in outputs/ and outputs/v4.4/." || exit 1
