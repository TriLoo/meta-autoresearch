# Supporting File Templates

Generate these files with project-specific content.

---

## baselines/current_best.json

```json
{
  "run_id": "baseline",
  "description": "{BASELINE_DESCRIPTION}",
  "date": "{TODAY_DATE}",
  "config": {
    {FOR EACH HP: "{hp_name}": {hp_value},}
  },
  "metrics": {
    {FOR EACH METRIC: "{metric_name}": {metric_value},}
    "score": {COMPUTED_SCORE}
  },
  {IF UPPER_BOUND:
  "upper_bound": {
    {FOR EACH METRIC: "{metric_name}": {ub_value},}
    "score": {UB_SCORE},
    "_note": "Same model without compression / oracle / etc."
  },
  "gap": {
    {FOR EACH METRIC: "{metric_name}": {value - ub_value},}
    "score": {SCORE - UB_SCORE}
  },
  }
  "notes": "{BASELINE_NOTES}"
}
```

---

## baselines/known_results.md

```markdown
# Known Experiment Results

> **READ THIS BEFORE PROPOSING ANY EXPERIMENT.**

## Model & Data

- Backbone: {MODEL}
- Task: {TASK}
- Eval metric: {METRIC} = {FORMULA}
- Train data: {TRAIN_SIZE} samples
- Val data: {VAL_SIZE} samples
- Hardware: {HARDWARE}
- Logging: {LOGGING_TOOL}

{IF UPPER_BOUND:
## Upper Bound

| Metric | Upper Bound | Current Best | Gap |
|--------|------------|-------------|-----|
{FOR EACH METRIC: | {name} | {ub} | {current} | {gap} |}
}

## Experiment History

### Baseline
| Metric | Value |
|--------|-------|
{FOR EACH METRIC: | {name} | {value} |}

{IF USER_PROVIDED_HISTORY:
### Prior Results
{PASTE USER'S KNOWN RESULTS HERE}
}

## Key Lessons
{FROM USER INPUT, or:
1. (No lessons yet -- will accumulate as experiments run)
}

## Untested Directions (Recommended Priority Order)
{FROM USER HINTS, ranked by expected impact}

## Dead-Ends (DO NOT RETRY)
{FROM USER INPUT, or:
(None yet -- failed experiments will be recorded here)
}

## Hyperparameter Search Status

### Baseline only (not yet searched)
| Parameter | Baseline Value | Ideas to Try |
|-----------|---------------|--------------|
{FOR EACH HP: | {name} | {baseline_value} | {suggestions or "TBD"} |}
```

---

## experiments/journal.md

```markdown
# Experiment Journal

> One line per run, append-only.
> Format: | run_id | description | score | {metric_names...} | delta | status |
{IF UPPER_BOUND: > Upper bound: score={UB_SCORE} ({metric details})}

## Runs

| run_id | description | score | {FOR EACH METRIC: {name} |} delta_score | status |
|--------|-------------|-------|{FOR EACH METRIC: --------|} ------------|--------|
| baseline | {BASELINE_DESC} | {SCORE} | {FOR EACH METRIC: {value} |} -- | BASELINE |
```

---

## experiments/leaderboard.csv

```csv
run_id,score,{FOR EACH METRIC: {name},}description,date,status
baseline,{SCORE},{FOR EACH METRIC: {value},}{BASELINE_DESC},{TODAY},BASELINE
```

---

## experiments/tutor_hints.md

```markdown
# Tutor Hints

> User-provided direction hints for the research loop.
> Checked by @researcher during each `/iterate`.
> Status: PENDING -> TESTED (outcome) or SKIPPED (reason)

(No hints yet. Use `/tutor <your idea>` to add one.)
```

---

## experiments/runs/baseline/config.env

```bash
# Baseline configuration
# All default values -- no overrides needed
{FOR EACH HP:
# {HP_NAME}="{HP_VALUE}"
}
```

---

## experiments/runs/baseline/metrics.json

```json
{
  {FOR EACH METRIC: "{metric_name}": {metric_value},}
  "score": {COMPUTED_SCORE}
}
```

---

## experiments/runs/baseline/notes.md

```markdown
# Baseline

## Config
{BASELINE_CONFIG_DESCRIPTION}

## Results
| Metric | Value |
|--------|-------|
{FOR EACH METRIC: | {name} | {value} |}
| **score** | **{SCORE}** |

## Notes
{BASELINE_NOTES}
```

---

## .claude/settings.json

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit",
        "hook": "bash -c 'FILE=\"$CLAUDE_FILE_PATH\"; case \"$FILE\" in {FOR EACH PROTECTED_PATH: *{path}*) echo \"BLOCKED: protected file\" >&2; exit 1;; } esac; exit 0'"
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hook": "bash -c 'if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -qE \"{SUSPICIOUS_METRIC_PATTERN}\"; then echo \"WARNING: suspicious metric detected!\" >&2; fi; exit 0'"
      }
    ]
  },
  "permissions": {
    "allow": [
      "Read(**)",
      "Glob(**)",
      "Grep(**)",
      "WebSearch(*)",
      "WebFetch(*)",
      "Write({PROJECT_ROOT}/**)",
      "Edit({PROJECT_ROOT}/**)",
      "Bash(bash scripts/*)",
      "Bash(python *)",
      "Bash(git *)",
      "Bash(ls *)",
      "Bash(cat *)",
      "Bash(tail *)",
      "Bash(head *)",
      "Bash(mkdir *)",
      "Bash(nohup *)",
      "Bash(chmod *)",
      "Bash(sort *)",
      "Bash(wc *)"
      {IF HAS_CODEX:,
      "Bash(node *codex*)",
      "Bash(codex *)"}
    ],
    "deny": [
      {FOR EACH PROTECTED_PATH: "Write({path})",}
      {FOR EACH PROTECTED_PATH: "Edit({path})",}
      "Bash(rm -rf *)"
    ]
  }
}
```
