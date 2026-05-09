# Target File Tree

Generate this structure under the user's project root. All paths are relative.

```
<project_root>/
|
|-- CLAUDE.md                              # Agent task book (most critical file)
|
|-- .claude/
|   |-- settings.json                      # Hooks + permissions
|   |-- agents/
|   |   |-- researcher.md                  # Literature + HP search + tutor hints
|   |   |-- experimenter.md                # Implement + run + Codex review
|   |   |-- analyst.md                     # Analyze results + gap tracking
|   |-- commands/
|       |-- iterate.md                     # Full autonomous loop
|       |-- run.md                         # Launch experiment
|       |-- smoke.md                       # Quick sanity test
|       |-- analyze.md                     # Analyze one run
|       |-- search.md                      # Literature / HP search
|       |-- diagnose.md                    # Root-cause diagnosis
|       |-- status.md                      # Current state overview
|       |-- retro.md                       # Failure retrospective
|       |-- backup.md                      # Git commit + push
|       |-- tutor.md                       # User direction hints
|
|-- baselines/
|   |-- current_best.json                  # Best run: config + metrics + upper bound
|   |-- known_results.md                   # Full history + dead-ends + HP search space
|
|-- experiments/
|   |-- journal.md                         # Append-only experiment log
|   |-- leaderboard.csv                    # Sortable run rankings
|   |-- tutor_hints.md                     # User-injected direction hints
|   |-- runs/
|   |   |-- baseline/
|   |       |-- config.env                 # Baseline hyperparameters
|   |       |-- metrics.json               # Baseline metric values
|   |       |-- notes.md                   # Baseline description
|   |-- retrospectives/                    # Failure retro documents
|
|-- scripts/
    |-- run_pipeline.sh                    # Unified: config -> train -> eval -> metrics -> backup
    |-- create_run.sh                      # Scaffold a new run directory
    |-- compare_runs.sh                    # Compare two runs' metrics
    |-- git_backup.sh                      # Git commit + push (if HAS_GIT)
```

## Conditional files

- `scripts/git_backup.sh` — only generate if HAS_GIT=true
- `.claude/commands/backup.md` — only useful if HAS_GIT=true (still generate, but note "git not configured")
- Codex permissions in `settings.json` — only add if HAS_CODEX=true

## Files that ALREADY exist (do NOT overwrite)

- User's training code (*.py, *.sh)
- User's data files
- User's existing .gitignore

## Files to make executable

```bash
chmod +x scripts/run_pipeline.sh scripts/create_run.sh scripts/compare_runs.sh
chmod +x scripts/git_backup.sh  # if generated
```
