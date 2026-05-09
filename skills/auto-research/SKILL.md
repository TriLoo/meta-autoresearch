---
name: auto-research
description: >
  This skill should be used when the user asks to "set up autonomous research",
  "bootstrap auto-research", "create an iterate loop for model optimization",
  "generate CLAUDE.md and experiment infrastructure", or any request to create
  an AI-driven ML experiment automation scaffold. It generates a complete
  directory structure (CLAUDE.md, sub-agents, slash commands, pipeline scripts,
  baseline tracking) from the user's project description, so they can
  immediately run `/iterate` to have the AI agent autonomously optimize their
  model. Supports optional Codex (GPT-5.4) integration when available.
version: 0.2.0
---

# Auto-Research Scaffold Generator

Generate a complete autonomous ML research infrastructure from a user's
project description. The output lets an AI agent independently run the full
research loop: **literature search → hypothesis → implement → train → evaluate
→ analyze → decide → repeat**.

## Prerequisites

Before generating anything, verify the user's codebase contains:

1. **Training entry point** — `run_train.sh`, `python train.py`, or equivalent
2. **Evaluation entry point** — `run_eval.sh`, `python eval.py`, or equivalent
3. **Machine-readable metric output** — JSON, CSV, or parseable stdout

**If prerequisites are partially met**, offer to fix them (see Step 0.5).
Only stop completely if there is NO training code at all.

## Step 0: Detect environment capabilities

### Codex detection
```bash
which codex 2>/dev/null && codex --version 2>/dev/null
ls ~/.claude/plugins/cache/openai-codex/ 2>/dev/null
```
- **HAS_CODEX=true** if either succeeds
- **HAS_CODEX=false** otherwise

All Codex features are additive — the system works fully without it.

### Git detection
```bash
git rev-parse --is-inside-work-tree 2>/dev/null && git remote -v 2>/dev/null
```
- **HAS_GIT=true** if inside a git repo with a remote
- **HAS_GIT=false** otherwise

## Step 1: Gather project context

Ask the user for ALL fields in a single prompt. Do NOT proceed until complete.
Use `AskUserQuestion` or direct conversation.

Read the full intake form from: `references/intake-form.md`

## Step 1.5: Scaffold adaptation (if user codebase has gaps)

After gathering context, assess the codebase readiness. If any of the
following issues exist, the Agent SHOULD fix them autonomously — these are
scaffolding changes that help the auto-research loop run, not experiment
changes.

### What the Agent MAY do without asking:

| Issue | Fix | Example |
|-------|-----|---------|
| Eval outputs unstructured text | Write a wrapper script that parses stdout → JSON | `scripts/parse_metrics.sh` |
| No unified run script | Create `scripts/run_pipeline.sh` from user's commands | Combine train + eval |
| Missing metric computation | Add score computation to pipeline (from user's formula) | `score = 0.4*A + 0.3*B + 0.3*C` |
| No config.env mechanism | Create a config.env → CLI args adapter | Wrapper shell script |
| Eval output in non-standard location | Add a copy step to pipeline | `cp /tmp/result.txt → metrics.json` |
| Missing .gitignore entries | Add standard ML ignores | `__pycache__/`, `wandb/`, `*.log` |
| No smoke test support | Add `SMOKE_TEST=1` handling (reduce data/epochs) | `--max_steps 500` |

### What the Agent MUST NEVER do without explicit user consent:

| Action | Why | Required |
|--------|-----|----------|
| **Invent or fabricate metrics** | Fake data corrupts the entire research loop | ABSOLUTE BAN |
| **Modify test/eval data** | Eval integrity is the foundation of all comparisons | User must explicitly approve AND understand the change |
| **Change metric definitions** | Alters what "improvement" means | User must explicitly approve |
| **Modify eval computation logic** | Could introduce bias or errors into scoring | User must explicitly approve |
| **Change data preprocessing** that affects eval | May silently change the eval distribution | User must explicitly approve |

**Rule of thumb:** The Agent can build **pipes and wrappers** around the
user's eval freely, but must NEVER change **what flows through those pipes**.
Metric values must always come from the user's original eval code.

### How to handle:

1. **Eval produces unstructured output:**
   - Read the eval script to understand its stdout format
   - Write a `scripts/parse_metrics.py` wrapper that extracts metrics into JSON
   - Verify by running once and comparing parsed vs raw output
   - Report to user what was created

2. **No eval script at all:**
   - Ask user: "How do you currently evaluate the model?"
   - If they describe a manual process, write a script that automates it
   - If no eval exists at all → STOP: "Evaluation is required. Please
     provide an eval script or describe how to measure {metric}."

3. **Metrics exist but in wrong format:**
   - Write an adapter (e.g., CSV→JSON, stdout parsing, log scraping)
   - Always preserve the original output alongside the parsed version
   - Never modify the original eval script

When performing any scaffold adaptation, document all changes in
`experiments/runs/baseline/notes.md` under a "## Scaffold Adaptations"
section, so the user and future agents know what was added.

## Step 2: Generate file tree

Read the complete target structure from: `references/file-tree.md`

Every generated file must use the user's **actual** metric names, model
architecture, file paths, and config params. Never leave placeholders like
`<your metric here>` in final output.

## Step 3: Generate CLAUDE.md

This is the most critical file — the agent's "task book".

Read the full CLAUDE.md template from: `references/claude-md-template.md`

Key rules:
- Fill in ALL sections with project-specific content
- Include `## Available Tools` section only if HAS_CODEX=true
- Codex references use phrasing like "if available" or "optional"
- Include `## Git Backup Policy` section only if HAS_GIT=true
- The Autonomous Loop must include tutor hints in Step 1 (Read State)

## Step 4: Generate sub-agents

Read agent templates from: `references/agent-templates.md`

Generate three agents in `.claude/agents/`:
- **researcher.md** — literature + HP search + tutor hints
- **experimenter.md** — implement one hypothesis + run training
- **analyst.md** — analyze results + compare to baseline/upper-bound

If HAS_CODEX=true, add Codex integration points:
- experimenter: `/codex:review` for > 50 LOC; `/codex:rescue` on failure
- analyst: recommend `/codex:rescue` for confusing results

## Step 5: Generate slash commands

Read command templates from: `references/command-templates.md`

Generate 10 commands in `.claude/commands/`:

| Command | Purpose |
|---------|---------|
| `/iterate` | Full autonomous research loop |
| `/run <id>` | Launch one experiment |
| `/smoke <id>` | Quick sanity test |
| `/analyze <id>` | Analyze completed run |
| `/search <topic>` | Literature / HP search |
| `/diagnose <problem>` | Root-cause diagnosis (Codex-enhanced if available) |
| `/status` | Current state overview |
| `/retro` | Failure retrospective (after 4+ consecutive failures) |
| `/backup [msg]` | Git commit + push (if HAS_GIT=true) |
| `/tutor <hint>` | User injects direction hints |

If HAS_CODEX=true:
- `/diagnose` delegates to `/codex:rescue`
- `/iterate` includes Codex second-opinion at research + analyze steps
- `/retro` includes Codex root-cause analysis step

If HAS_CODEX=false:
- `/diagnose` uses Claude's own systematic debugging
- All features work, just without independent second opinion

## Step 6: Generate scripts

Read script templates from: `references/script-templates.md`

Generate in `scripts/`:
- **run_pipeline.sh** — unified config.env → train → eval → metrics → backup
- **create_run.sh** — scaffold a new run directory with templates
- **compare_runs.sh** — compare two runs' metrics + check guardrails
- **git_backup.sh** — commit + push (only if HAS_GIT=true)

Adapt training/eval commands to match the user's declared interfaces.

## Step 7: Generate supporting files

Read templates from: `references/supporting-files.md`

Generate:
- `baselines/current_best.json` — baseline config + metrics + upper bound
- `baselines/known_results.md` — experiment history scaffold
- `experiments/journal.md` — append-only log with header row
- `experiments/leaderboard.csv` — sortable CSV with baseline row
- `experiments/tutor_hints.md` — empty hint file with instructions
- `experiments/runs/baseline/` — baseline run directory
- `experiments/retrospectives/` — empty directory for future retros
- `.claude/settings.json` — hooks for file protection + metric anomaly detection

If HAS_CODEX=true, add `Bash(codex *)` and `Bash(node *codex*)` to permissions.

## Step 8: Verify and summarize

Run the verification checklist from: `references/verification-checklist.md`

Print a summary showing:
- All files created (grouped by directory)
- Codex integration status (ENABLED / NOT AVAILABLE)
- Git backup status (ENABLED / NOT AVAILABLE)
- Quick-start commands: `/status` → `/tutor` → `/iterate` → `/backup`

## Key principles

Read the full principles list from: `references/principles.md`

Summary:
1. **Project-specific** — never leave generic placeholders
2. **One variable at a time** — enforce in iterate loop
3. **Dead-end tracking** — known_results.md is institutional memory
4. **Tutor hints flow through** — /tutor → tutor_hints.md → @researcher → /iterate
5. **Smoke before commit** — code changes require smoke test
6. **Git backup** — auto-backup after every run (if available)
7. **Guardrails are hard limits** — hooks enforce, not just instructions
8. **Codex is additive** — never required, enhances when present
9. **Scaffold freely, metrics never** — Agent may build wrappers/adapters, but must NEVER fabricate metrics, modify test data, or change eval logic without explicit user consent
