# Script Templates

Generate these scripts in `scripts/`. Adapt training and eval commands to
the user's declared interface. Replace `{PLACEHOLDERS}`.

---

## scripts/run_pipeline.sh

```bash
#!/usr/bin/bash
# run_pipeline.sh -- Unified experiment pipeline
# Usage: bash scripts/run_pipeline.sh <run_id>
#
# Reads config from experiments/runs/<run_id>/config.env
# Supports SMOKE_TEST=1 for quick validation

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

RUN_ID="${1:?Usage: bash scripts/run_pipeline.sh <run_id>}"
RUN_DIR="experiments/runs/${RUN_ID}"

[ ! -d "$RUN_DIR" ] && echo "[ERROR] Run dir not found: $RUN_DIR" && exit 1
[ ! -f "$RUN_DIR/config.env" ] && echo "[ERROR] config.env not found" && exit 1

# ---- Defaults (match current baseline) ----
{FOR EACH HP: HP_NAME="default_value"}
SMOKE_TEST=0
EXTRA_TRAIN_ARGS=""
EXTRA_EVAL_ARGS=""

# ---- Load overrides ----
source "$RUN_DIR/config.env"

# ---- Smoke test ----
if [ "$SMOKE_TEST" = "1" ]; then
    echo "=== SMOKE TEST MODE ==="
    {SMOKE_OVERRIDE: e.g. EXTRA_TRAIN_ARGS="$EXTRA_TRAIN_ARGS --max_steps 500"}
fi

# ---- Run header ----
BASEFOLDER="autoresearch_${RUN_ID}"
echo "============================================================"
echo "  Run ID:    ${RUN_ID}"
{FOR EACH KEY HP: echo "  {HP_NAME}: ${HP_VAR}"}
echo "  Smoke:     ${SMOKE_TEST}"
echo "  Started:   $(date)"
echo "============================================================"

# ---- Save resolved config ----
cat > "$RUN_DIR/resolved_config.txt" << CONFIGEOF
{FOR EACH HP: HP_NAME=$HP_VAR}
CONFIGEOF

# ---- Activate environment ----
{USER_ENV_ACTIVATION: e.g. "conda activate myenv" or "source venv/bin/activate"}

# ---- Training ----
echo "[$(date)] Starting training..."
{USER_TRAINING_COMMAND with $HP_VARS substituted} \
    2>&1 | tee "$RUN_DIR/train.log"

train_exit=${PIPESTATUS[0]}
if [ $train_exit -ne 0 ]; then
    echo "[$(date)] ERROR: Training failed (exit $train_exit)"
    echo "TRAIN_FAILED" > "$RUN_DIR/status"
    exit $train_exit
fi

# ---- Evaluation ----
echo "[$(date)] Starting evaluation..."
{USER_EVAL_COMMAND with checkpoint path substituted} \
    2>&1 | tee "$RUN_DIR/eval.log"

eval_exit=${PIPESTATUS[0]}
if [ $eval_exit -ne 0 ]; then
    echo "[$(date)] ERROR: Evaluation failed (exit $eval_exit)"
    echo "EVAL_FAILED" > "$RUN_DIR/status"
    exit $eval_exit
fi

# ---- Collect metrics ----
{COPY or PARSE metrics into $RUN_DIR/metrics.json}
# Compute composite score and print results
python3 -c "
import json
with open('$RUN_DIR/metrics.json') as f:
    m = json.load(f)
{SCORE_COMPUTATION: project-specific}
print(f'  score: {score:.4f}')
{IF UPPER_BOUND:
# Gap vs upper bound
{GAP_COMPUTATION}
}
m['score'] = round(score, 4)
with open('$RUN_DIR/metrics.json', 'w') as f:
    json.dump(m, f, indent=2)
"

echo "COMPLETED" > "$RUN_DIR/status"
echo "[$(date)] Pipeline finished for ${RUN_ID}"

# ---- Auto git backup (if enabled) ----
{IF HAS_GIT:
bash "$SCRIPT_DIR/git_backup.sh" "run ${RUN_ID}: $(head -1 "$RUN_DIR/notes.md" 2>/dev/null | sed 's/^# //' || echo 'complete')" || true
}
```

---

## scripts/create_run.sh

```bash
#!/usr/bin/bash
# create_run.sh -- Create a new run directory with templates
# Usage: bash scripts/create_run.sh <run_id> [description]

set -euo pipefail
PROJECT_DIR="$(dirname "$(dirname "$(realpath "$0")")")"
RUN_ID="${1:?Usage: bash scripts/create_run.sh <run_id> [description]}"
RUN_DIR="$PROJECT_DIR/experiments/runs/${RUN_ID}"

[ -d "$RUN_DIR" ] && echo "[ERROR] Already exists: $RUN_DIR" && exit 1
mkdir -p "$RUN_DIR"

cat > "$RUN_DIR/config.env" << 'EOF'
# Only set variables that DIFFER from baseline.
# {FOR EACH HP: # HP_NAME="default"}
# SMOKE_TEST=0
EOF

cat > "$RUN_DIR/notes.md" << EOF
# Run ${RUN_ID}
## Hypothesis
<what and why>
## Expected Outcome
<predicted delta>
## Config Changes
<list exact changes>
EOF

echo "[OK] Created: $RUN_DIR"
echo "  1. Edit config.env  2. Edit notes.md  3. bash scripts/run_pipeline.sh $RUN_ID"
```

---

## scripts/compare_runs.sh

```bash
#!/usr/bin/bash
# compare_runs.sh -- Compare metrics between two runs
# Usage: bash scripts/compare_runs.sh <run1> <run2>

set -euo pipefail
PROJECT_DIR="$(dirname "$(dirname "$(realpath "$0")")")"
RUN1="${1:?Usage: bash scripts/compare_runs.sh <run1> <run2>}"
RUN2="${2:?Usage: bash scripts/compare_runs.sh <run1> <run2>}"

M1="$PROJECT_DIR/experiments/runs/${RUN1}/metrics.json"
M2="$PROJECT_DIR/experiments/runs/${RUN2}/metrics.json"
[ ! -f "$M1" ] && echo "[ERROR] Metrics not found: $RUN1" && exit 1
[ ! -f "$M2" ] && echo "[ERROR] Metrics not found: $RUN2" && exit 1

python3 << PYEOF
import json
with open("$M1") as f: m1 = json.load(f)
with open("$M2") as f: m2 = json.load(f)

metrics = {METRIC_KEYS_LIST: e.g. ['RR_AUC', 'AC_AUC', 'LP_AUC', 'score']}

print(f"\n{'Metric':<20} {'$RUN1':>12} {'$RUN2':>12} {'Delta':>12}")
print("-" * 60)
for k in metrics:
    v1 = m1.get(k, 0)
    v2 = m2.get(k, 0)
    d = v2 - v1
    sign = "+" if d >= 0 else ""
    mark = " ok" if d > 0.0005 else (" BAD" if d < -0.0005 else "")
    print(f"{k:<20} {v1:>12.4f} {v2:>12.4f} {sign}{d:>11.4f}{mark}")

# Guardrail check
drops = [k for k in metrics if k != 'score' and m2.get(k,0) - m1.get(k,0) < -{REGRESSION_THRESHOLD}]
print()
if drops:
    print("WARNING: Subtask regression > {REGRESSION_THRESHOLD}!")
    for d in drops: print(f"  - {d}")
else:
    print("OK: No subtask regression.")

{IF UPPER_BOUND:
# Gap vs upper bound
ub = {UPPER_BOUND_DICT}
print(f"\n{'Metric':<20} {'UpperBound':>12} {'$RUN2':>12} {'Gap':>12}")
print("-" * 60)
for k in [k for k in metrics if k in ub]:
    v = m2.get(k, 0)
    g = v - ub[k]
    print(f"{k:<20} {ub[k]:>12.4f} {v:>12.4f} {'+' if g>=0 else ''}{g:>11.4f}")
}
PYEOF
```

---

## scripts/git_backup.sh (only if HAS_GIT=true)

```bash
#!/usr/bin/bash
# git_backup.sh -- Commit and push to remote
# Usage: bash scripts/git_backup.sh [message]

set -euo pipefail
PROJECT_DIR="$(dirname "$(dirname "$(realpath "$0")")")"
cd "$PROJECT_DIR"

MSG="${1:-"auto-backup: $(date '+%Y%m%d-%H%M')"}"

git add -A experiments/ baselines/ CLAUDE.md scripts/ .claude/ *.py *.md 2>/dev/null || true

if git diff --cached --quiet; then
    echo "[git_backup] Nothing to commit."
    exit 0
fi

git commit -m "$MSG"
BRANCH=$(git branch --show-current)
git push origin "$BRANCH" 2>&1 || echo "[git_backup] Push failed (committed locally)."
echo "[git_backup] Done."
```
