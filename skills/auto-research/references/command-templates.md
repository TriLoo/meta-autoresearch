# Slash Command Templates

Generate these 10 commands in `.claude/commands/`. Each command must be
self-contained with usage line, numbered steps, and clear output expectations.
Replace `{PLACEHOLDERS}` with project-specific values.

---

## iterate.md

```markdown
Run one full autonomous research iteration for {PROJECT_NAME}.

## Pre-flight Checks
1. Read `baselines/current_best.json` for current best score.
2. Read `experiments/journal.md` (last 10 entries) for recent history.
3. Read `experiments/leaderboard.csv` for top runs.
4. Read `baselines/known_results.md` for dead-ends and lessons.
5. Read `experiments/tutor_hints.md` for user-injected direction hints.

## Research Phase
6. Use @researcher to find literature AND HP strategies, propose 3 hypotheses.
   - Must search arxiv + HuggingFace (last 12 months)
   - Must consider HP tuning: {HP_LIST}
   - Must check tutor hints (prioritize PENDING hints)
   - Must check against known dead-ends (with nuance)
   - At least 1 hypothesis should be HP-focused
   - At least 1 should address tutor hints (if any)
{IF HAS_CODEX:
7. **Optional: Codex second opinion.** If last 2+ runs failed or
   @researcher's results are ambiguous, use `/codex:rescue` for
   independent analysis.
}

## Propose & Plan
8. Pick highest expected-value hypothesis (delta / cost ratio).
9. Plan implementation:
   - If > {MAX_LOC} LOC -> STOP and ask user
   - If touching data pipeline -> STOP and ask user
{IF HAS_CODEX:    - For code changes > 50 LOC: `/codex:review` before committing}
10. Create `experiments/runs/<run_id>/` with `config.env` and `notes.md`.

## Execute
11. For risky changes (new loss, new module): smoke test first:
    ```bash
    SMOKE_TEST=1 bash scripts/run_pipeline.sh <run_id>
    ```
    If metric < {SMOKE_LOW} or > {SMOKE_HIGH} -> debug, don't proceed.
    Pure HP changes -> skip smoke test.
12. Launch full run:
    ```bash
    bash scripts/run_pipeline.sh <run_id>
    ```
13. Monitor by tailing train.log periodically.

## Analyze & Log
14. When complete, use @analyst to analyze results.
15. Append one line to `experiments/journal.md`.
16. Append row to `experiments/leaderboard.csv`.
17. If new best: update `baselines/current_best.json`.
18. If a tutor hint was tested: update its status in `tutor_hints.md`.

{IF HAS_GIT:
## Git Backup
19. ```bash
    bash scripts/git_backup.sh "run <run_id>: <one-line summary>"
    ```
}

{IF HAS_CODEX:
## Diagnose Failures
20. If run fails or results are confusing:
    - Use `/codex:rescue` for independent diagnosis
    - Check train.log for loss curves, NaN, gradient issues
}

## Decide
21. **CONTINUE**: score improved or promising direction -> next iteration.
22. **PIVOT**: no improvement but new hypothesis -> different direction.
    Alternate between structural changes and HP tuning.
23. **STOP**: guardrail triggered or 4 consecutive failures -> /retro.

## Stop Conditions
- Any guardrail from CLAUDE.md triggered
- 4 consecutive runs with no score improvement -> /retro
- 10 iterations this session -> write session retrospective and pause
```

---

## run.md

```markdown
Launch an experiment with the given run_id.

**Usage:** `/run <run_id>`

The run_id is: $ARGUMENTS

## Steps
1. Verify `experiments/runs/$ARGUMENTS/config.env` exists.
2. Read config.env and display key parameters.
3. Check against `baselines/known_results.md` for dead-ends.
4. Launch:
   ```bash
   nohup bash scripts/run_pipeline.sh $ARGUMENTS > experiments/runs/$ARGUMENTS/pipeline.log 2>&1 &
   echo $! > experiments/runs/$ARGUMENTS/pid
   ```
5. Report PID and suggest monitoring:
   ```bash
   tail -f experiments/runs/$ARGUMENTS/train.log
   ```
6. When complete, suggest `/analyze $ARGUMENTS`.
```

---

## smoke.md

```markdown
Quick smoke test before a full training run.

**Usage:** `/smoke <run_id>`

The run_id is: $ARGUMENTS

## Steps
1. Verify `experiments/runs/$ARGUMENTS/config.env` exists.
2. Run with SMOKE_TEST=1:
   ```bash
   SMOKE_TEST=1 bash scripts/run_pipeline.sh $ARGUMENTS 2>&1 | tail -50
   ```
3. Check results:
   - Metric < {SMOKE_LOW} -> BROKEN, debug before full run
   - Metric > {SMOKE_HIGH} -> SUSPICIOUS, check for leakage
   - Metric in [{SMOKE_LOW}, {SMOKE_HIGH}] -> OK, safe to launch full run
4. Report verdict and recommend next action.
```

---

## analyze.md

```markdown
Analyze the results of a completed experiment run.

**Usage:** `/analyze <run_id>`

The run_id is: $ARGUMENTS

## Steps
1. Read `experiments/runs/$ARGUMENTS/metrics.json`.
2. Read `experiments/runs/$ARGUMENTS/config.env`.
3. Read last 50 lines of `experiments/runs/$ARGUMENTS/train.log`.
4. Load `baselines/current_best.json` for comparison.
5. Compute deltas for all metrics.
6. Check guardrails (subtask regression > {REGRESSION_THRESHOLD}).
7. Write detailed analysis to `experiments/runs/$ARGUMENTS/notes.md`.
8. If NEW_BEST: update `baselines/current_best.json`.
9. Update journal.md and leaderboard.csv.
10. If regression: note in `baselines/known_results.md`.
{IF HAS_CODEX:
11. If results confusing: use `/codex:rescue` for independent diagnosis.
}
{IF HAS_GIT:
12. ```bash
    bash scripts/git_backup.sh "analyze $ARGUMENTS: <verdict>"
    ```
}
```

---

## search.md

```markdown
Search for literature or hyperparameter strategies on a specific topic.

**Usage:** `/search <topic>`

The topic is: $ARGUMENTS

## Steps
1. Use @researcher to search for recent work (last 12 months) on: **$ARGUMENTS**
2. Focus: arxiv (cs.CL, cs.IR, cs.LG), HuggingFace, blogs.
   If HP topic: search for best practices for similar-scale models.
3. Cross-reference with `baselines/known_results.md`.
{IF HAS_CODEX:
4. If web results thin: `/codex:rescue` for Codex's knowledge.
}
5. Output top 3 findings with: title, URL, key result, applicability.
6. Append to `experiments/literature_notes.md`.
```

---

## diagnose.md

{IF HAS_CODEX:
```markdown
Get a Codex (GPT-5.4) second opinion on a specific problem.

**Usage:** `/diagnose <description>`

The problem is: $ARGUMENTS

## Steps
1. Gather context: relevant config.env, metrics.json, train.log (last 100 lines),
   baselines/current_best.json, recent experiments/journal.md.
2. Delegate to `/codex:rescue` with clear framing:
   - What was tried (exact config)
   - What happened (exact metrics or error)
   - What was expected
   - What's been ruled out
3. Review Codex output against `baselines/known_results.md`.
4. Document findings in relevant notes.md or journal.md.
```
}

{IF NOT HAS_CODEX:
```markdown
Systematically diagnose a problem with a run or experiment.

**Usage:** `/diagnose <description>`

The problem is: $ARGUMENTS

## Steps
1. Gather context: relevant config.env, metrics.json, train.log (last 100 lines),
   baselines/current_best.json, recent experiments/journal.md.
2. Systematic checks:
   - Loss curve: is it decreasing? NaN? Spikes?
   - Gradient norms: exploding or vanishing?
   - Learning rate schedule: correct warmup/decay?
   - Data loading: correct batch size, shuffling, truncation?
   - Config diff: exactly one thing changed from baseline?
   - Previous runs: does this match a known dead-end pattern?
3. Cross-reference with `baselines/known_results.md`.
4. Document findings and recommended fix in relevant notes.md.
```
}

---

## status.md

```markdown
Show current optimization state.

## Steps
1. Load and display `baselines/current_best.json` (score + all metrics).
2. Show last 10 entries from `experiments/journal.md`.
3. Show top 10 from `experiments/leaderboard.csv` (sorted by score).
4. Count consecutive failures (runs not beating baseline).
   If >= 3: warn that /retro may be needed soon.
5. Show PENDING tutor hints from `experiments/tutor_hints.md`.
6. Show top 3 untested directions from `baselines/known_results.md`.
```

---

## retro.md

```markdown
Write a retrospective after 4+ consecutive failed experiments.

## Steps
1. Read last 10 entries from `experiments/journal.md`.
2. Read configs and notes for each failed run.
3. Read `baselines/current_best.json` and `baselines/known_results.md`.
4. Analyze patterns: common failure mode? same direction? near-misses?
5. Root cause: architecture limit? HP exhaustion? data issue? code bug?
{IF HAS_CODEX:
6. Use `/codex:rescue` for independent root-cause analysis.
}
7. Write retrospective to `experiments/retrospectives/retro-YYYYMMDD.md`.
8. Update `baselines/known_results.md` with new dead-ends.
9. Recommend a fundamentally different direction.
{IF HAS_GIT:
10. ```bash
    bash scripts/git_backup.sh "retro: <date> -- <pivot direction>"
    ```
}
```

---

## backup.md

```markdown
Commit all changes and push to GitHub.

**Usage:** `/backup [commit message]`

Commit message (optional): $ARGUMENTS

## Steps
1. Check git status.
2. Run: `bash scripts/git_backup.sh "$ARGUMENTS"`
   If no message: auto-generates with timestamp.
3. Report what was committed and pushed.

## When to use
- After updating `baselines/current_best.json`
- After writing a retrospective
- After editing model/training code
- After updating `baselines/known_results.md`
(Also auto-runs after each `scripts/run_pipeline.sh`)
```

---

## tutor.md

```markdown
Record a user-provided direction hint for the research loop.

**Usage:** `/tutor <direction or idea>`

The hint is: $ARGUMENTS

## Steps
1. Append to `experiments/tutor_hints.md` with timestamp:
   ```markdown
   ### [YYYY-MM-DD HH:MM] User Hint
   $ARGUMENTS
   - Status: PENDING
   ```
2. Confirm recording to user.
3. Explain usage:
   - @researcher reads tutor_hints.md and prioritizes PENDING hints
   - /iterate checks hints in research phase
   - After testing, status changes to TESTED (outcome) or SKIPPED (reason)

## Notes
- Hints are suggestions, not commands -- agent evaluates against known results
- Multiple hints accumulate; checked in order
- Agent may SKIP a hint if it matches a known dead-end (with explanation)
```
