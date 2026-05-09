# CLAUDE.md Template

Generate this file with ALL placeholders replaced by project-specific content.
Sections marked `[IF HAS_CODEX]` are only included when Codex is detected.
Sections marked `[IF HAS_GIT]` are only included when git is detected.

---

```markdown
# {PROJECT_NAME} -- Autonomous Optimization

## Goal

{BACKGROUND: 2-3 sentences describing the model, task, and data.}

### Targets

Primary metric: `{METRIC_NAME}`
Formula: `{SCORE_FORMULA}`
Current baseline: {BASELINE_VALUE}
Target: {TARGET_VALUE}
{IF UPPER_BOUND: Upper bound (no compression / oracle): {UPPER_BOUND_VALUE}}

Always report: `score`, `worst_subtask` (if multi-task).
{IF UPPER_BOUND: Also report `compression_gap = score - upper_bound`.}

A run that improves `score` but tanks any single subtask by > {REGRESSION_THRESHOLD}
is NOT an improvement -- flag it and require explicit user justification.

[IF HAS_CODEX]
## Available Tools

You have access to **Codex (GPT-5.4)** via the system:
- `/codex:rescue` -- Delegate complex debugging or implementation to Codex.
- `/codex:review` -- Have Codex review code changes before committing.
- `/codex:adversarial-review` -- Challenge your approach; Codex looks for flaws.

Use Codex proactively when:
- Stuck on a bug > 10 minutes
- Want independent analysis of a failed run
- Code change > 50 LOC
- Need research deep-dive on a specific technique
- Want second opinion on hyperparameter strategy
[END IF HAS_CODEX]

## Score Definition (FIXED -- do not change)

```
score = {SCORE_FORMULA}
```

## Architecture Overview

{MODEL_ARCHITECTURE: describe model components, data flow, key modules}

## Baseline

See `baselines/current_best.json` for exact numbers.

| Metric | Current | {IF UPPER_BOUND: Upper Bound | Gap |}
|--------|---------|{IF UPPER_BOUND: ------------|-----|} |
{FOR EACH METRIC: | {name} | {value} | {IF UPPER_BOUND: {ub_value} | {gap} |}}
| **score** | **{SCORE}** | {IF UPPER_BOUND: **{UB_SCORE}** | **{GAP}** |}

**Config:** {KEY_BASELINE_PARAMS}
**Logging:** {LOGGING_TOOL: wandb/tensorboard/...}

Update `baselines/current_best.json` ONLY when a new run beats current best
on `score` AND no subtask drops by > {REGRESSION_THRESHOLD}.

## Known Results & Dead-Ends

Read `baselines/known_results.md` before proposing ANY experiment.

### Confirmed dead-ends:
{FROM USER INPUT, or: "None yet -- this section will grow as experiments run."}

### Dead-end nuances:
Some failures are configuration-specific. A related but distinct approach
may still work. Always note the exact config that failed.

## Priority Directions

{RANK FROM USER HINTS + general best practices.}

### P0: {highest_priority_direction}
{description + expected impact + implementation approach}

### P1: {next_direction}
{description + expected impact}

{... more as needed}

## The Autonomous Loop

One iteration approx {ESTIMATED_TIME}. Follow these steps precisely:

### Step 1: Read State
```bash
cat baselines/current_best.json
tail -20 experiments/journal.md
head -15 experiments/leaderboard.csv
cat baselines/known_results.md
cat experiments/tutor_hints.md
```

### Step 2: Research
Use @researcher. At least 2 web searches before proposing.
Check `experiments/tutor_hints.md` for user-suggested directions to prioritize.
{IF HAS_CODEX: Use `/codex:rescue` for second opinion when stuck.}

### Step 3: Propose ONE Hypothesis
- Must be minimal change vs current best (1 variable at a time)
- Check `baselines/known_results.md` to avoid dead-ends
- Write reasoning in `experiments/runs/<run_id>/notes.md`

### Step 4: Plan the Diff
- If > {MAX_LOC} LOC or changes data pipeline -> STOP and ask user
{IF HAS_CODEX: - For changes > 50 LOC, use `/codex:review` before running}

### Step 5: Run
```bash
bash scripts/run_pipeline.sh <run_id>
```

### Step 6: Analyze
Use @analyst. Compare to baseline. Write notes.md.
{IF HAS_CODEX: If results confusing: `/codex:rescue` for diagnosis.}

### Step 7: Log Results
Append to `experiments/journal.md` and `experiments/leaderboard.csv`.

{IF HAS_GIT:
### Step 7.5: Git Backup
```bash
bash scripts/git_backup.sh "run <run_id>: <summary>"
```
}

### Step 8: Decide
- CONTINUE: score improved or promising
- PIVOT: no improvement but new hypothesis
- STOP: 4 consecutive failures -> /retro

## Smoke Tests

For risky changes (new loss, new module, pipeline changes):
1. Set `SMOKE_TEST=1` in config.env
2. Runs reduced data/epochs
3. If metric < {SMOKE_LOW_THRESHOLD} or > {SMOKE_HIGH_THRESHOLD} -> STOP and debug
4. Only launch full run after smoke passes

## Run Conventions

- run_id format: `YYYYMMDD-HHMM-<short-tag>`
- Each run directory: config.env, train.log, metrics.json, notes.md
- Seed fixed at 42 unless ablating
- Max 1 hyperparameter change per run

## Guardrails (STOP and ask user)

- Run would take > {MAX_TIME}
- Change eval data, metric computation, or task definitions
- Change backbone model ({BACKBONE_MODEL})
- Modify > {MAX_LOC} LOC in one diff
- 4 consecutive runs with no improvement -> /retro
- Metric > {SUSPICIOUS_THRESHOLD} (possible leakage)
- Adding new dependencies or changing data format

**ABSOLUTE BANS (never do, even during /iterate):**
- NEVER invent or fabricate metric values
- NEVER modify test/evaluation data
- NEVER change metric definitions, scoring formulas, or eval logic
- These require EXPLICIT, INFORMED user approval every time
- If you think changing metrics/data would help, STOP and explain WHY

**What you CAN do freely:**
- Write wrapper scripts around eval (parse stdout -> JSON)
- Create config adapters (config.env -> CLI args)
- Add smoke test support, helper scripts in scripts/

## Files You Own
{LIST OF EDITABLE FILES}

## Files You Must NOT Touch
{LIST OF PROTECTED FILES FROM USER CONSTRAINTS}

## Useful Commands

- `/iterate` -- full autonomous research loop
- `/run <id>` -- launch experiment
- `/smoke <id>` -- quick sanity test
- `/analyze <id>` -- analyze completed run
- `/search <topic>` -- literature / HP search
- `/diagnose <problem>` -- root-cause diagnosis
- `/status` -- current state overview
- `/retro` -- failure retrospective
- `/tutor <hint>` -- inject user direction hint
{IF HAS_GIT: - `/backup [msg]` -- git commit + push}
{IF HAS_CODEX: - `/codex:rescue` -- delegate to Codex (GPT-5.4)}
{IF HAS_CODEX: - `/codex:review` -- code review before training}
{IF HAS_CODEX: - `/codex:adversarial-review` -- challenge your approach}
- `@researcher` -- search literature + HP strategies
- `@analyst` -- analyze results in depth
- `@experimenter` -- implement and run one hypothesis

{IF HAS_GIT:
## Git Backup Policy

Automatic: `run_pipeline.sh` auto-commits after each run.
Manual: `/backup` after editing baselines, code, or known_results.
Never committed: .log files, __pycache__/, wandb/, checkpoints/, datasets/
}

## Hyperparameter Search Space

| Parameter | Tested Values | Untested Ideas |
|-----------|--------------|----------------|
{FOR EACH HP from user input: | {name} | {tested or "baseline only"} | {suggestions} |}
```
