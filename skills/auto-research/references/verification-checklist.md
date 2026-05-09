# Verification Checklist

Run this after generating all files. Every item must pass.

## Core files

- [ ] `CLAUDE.md` exists at project root
- [ ] `CLAUDE.md` has ALL required sections:
  - [ ] Goal + Targets
  - [ ] Score Definition
  - [ ] Architecture Overview
  - [ ] Baseline (with metrics table)
  - [ ] Known Results & Dead-Ends
  - [ ] Priority Directions (P0, P1, ...)
  - [ ] The Autonomous Loop (8 steps)
  - [ ] Smoke Tests
  - [ ] Run Conventions
  - [ ] Guardrails
  - [ ] Files You Own / Must NOT Touch
  - [ ] Useful Commands
  - [ ] Hyperparameter Search Space
- [ ] `CLAUDE.md` contains NO unresolved placeholders (`<...>` or `{...}`)

## Sub-agents

- [ ] `.claude/agents/researcher.md` exists with correct frontmatter
- [ ] `.claude/agents/experimenter.md` exists with correct frontmatter
- [ ] `.claude/agents/analyst.md` exists with correct frontmatter
- [ ] All agents reference project-specific metrics and config

## Slash commands

- [ ] `.claude/commands/iterate.md` exists (the core loop)
- [ ] `.claude/commands/run.md` exists
- [ ] `.claude/commands/smoke.md` exists
- [ ] `.claude/commands/analyze.md` exists
- [ ] `.claude/commands/search.md` exists
- [ ] `.claude/commands/diagnose.md` exists
- [ ] `.claude/commands/status.md` exists
- [ ] `.claude/commands/retro.md` exists
- [ ] `.claude/commands/backup.md` exists
- [ ] `.claude/commands/tutor.md` exists
- [ ] Total: 10 commands

## Baselines & experiments

- [ ] `baselines/current_best.json` has correct baseline metrics
- [ ] `baselines/known_results.md` exists with proper sections
- [ ] `experiments/journal.md` exists with header row + baseline entry
- [ ] `experiments/leaderboard.csv` exists with header + baseline row
- [ ] `experiments/tutor_hints.md` exists with instructions
- [ ] `experiments/runs/baseline/config.env` exists
- [ ] `experiments/runs/baseline/metrics.json` exists
- [ ] `experiments/runs/baseline/notes.md` exists
- [ ] `experiments/retrospectives/` directory exists

## Scripts

- [ ] `scripts/run_pipeline.sh` exists and is executable
- [ ] `scripts/run_pipeline.sh` uses correct training command
- [ ] `scripts/run_pipeline.sh` uses correct eval command
- [ ] `scripts/run_pipeline.sh` computes score correctly
- [ ] `scripts/create_run.sh` exists and is executable
- [ ] `scripts/compare_runs.sh` exists and is executable

## Settings

- [ ] `.claude/settings.json` exists
- [ ] PreToolUse hook blocks writes to ALL protected files
- [ ] PostToolUse hook checks for suspicious metric values

## Conditional checks (Codex)

If HAS_CODEX=true:
- [ ] `CLAUDE.md` has "Available Tools" section with Codex commands
- [ ] `.claude/settings.json` allows `Bash(codex *)` and `Bash(node *codex*)`
- [ ] `iterate.md` includes Codex second-opinion steps
- [ ] `diagnose.md` delegates to `/codex:rescue`
- [ ] `retro.md` includes Codex root-cause step
- [ ] `experimenter.md` mentions `/codex:review` for large changes

If HAS_CODEX=false:
- [ ] No command DEPENDS on Codex (all have fallback behavior)
- [ ] `diagnose.md` uses Claude's own systematic debugging

## Conditional checks (Git)

If HAS_GIT=true:
- [ ] `scripts/git_backup.sh` exists and is executable
- [ ] `run_pipeline.sh` calls git_backup.sh at the end
- [ ] `CLAUDE.md` has "Git Backup Policy" section
- [ ] `iterate.md` includes git backup step

If HAS_GIT=false:
- [ ] `backup.md` notes that git is not configured
- [ ] No script assumes git availability

## Smoke test

- [ ] Run: `SMOKE_TEST=1 bash scripts/run_pipeline.sh baseline`
- [ ] Verify it completes without errors
- [ ] Verify metrics.json is produced
- [ ] Verify score is computed correctly

## Scaffold adaptation integrity

- [ ] No new metric definitions were invented (all metrics come from user's eval)
- [ ] No test/eval data was modified
- [ ] No eval computation logic was changed
- [ ] If wrapper scripts were created (parse_metrics.py, etc.):
  - [ ] Wrapper output matches original eval output (spot-check at least 1 sample)
  - [ ] All adaptations documented in `experiments/runs/baseline/notes.md`
- [ ] If user chose SCAFFOLD_MODE=B (ask first), all adaptations were approved
- [ ] If user chose SCAFFOLD_MODE=C (hands off), no existing files were modified
