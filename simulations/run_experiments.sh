#!/usr/bin/env bash
# Re-run the BehaviorSpace experiments behind data/validation/ (NetLogo 6.4.0, headless).
#   bash simulations/run_experiments.sh <experiment-name> [output.csv]
# Example: bash simulations/run_experiments.sh 1994-2003 data/validation/1994-2003-table.csv
# The experiment definitions are in simulations/behaviorspace_experiments_v4.4.xml; they are inserted
# into a temporary copy of the model before the run. Set NETLOGO_HOME to the NetLogo installation.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXP="$1"; OUT="${2:-$REPO/outputs/$EXP.csv}"
: "${NETLOGO_HOME:?set NETLOGO_HOME to the NetLogo 6.4.0 installation directory}"
TMP="$(mktemp -d)"; MODEL="$TMP/model.nlogo"
python3 - "$REPO/model/CAMPS-Japan_v4.4.nlogo" "$REPO/simulations/behaviorspace_experiments_v4.4.xml" "$MODEL" <<'PY'
import sys, re
m, x, out = sys.argv[1:]
s = open(m, encoding='utf8').read(); e = open(x, encoding='utf8').read()
body = re.search(r'<experiments>(.*)</experiments>', e, re.S).group(1)
s = re.sub(r'<experiments>.*?</experiments>', lambda _: '<experiments>' + body + '</experiments>', s, count=1, flags=re.S)
open(out, 'w', encoding='utf8').write(s)
PY
java -Xmx6g -Dfile.encoding=UTF-8 -cp "$NETLOGO_HOME/app/netlogo-6.4.0.jar" org.nlogo.headless.Main \
  --model "$MODEL" --experiment "$EXP" --table "$OUT" --threads "${THREADS:-2}"
echo "wrote $OUT"
