# Key Principles for Auto-Research Scaffold Generation

These are hard rules. Every generated file must follow ALL of them.

---

## 1. Project-specific, not generic

Every generated file must use the user's ACTUAL metric names, model
architecture, file paths, and config parameters. Never leave placeholders
like `<your metric here>` or `{TODO}` in final output. If a value is
unknown, ask the user before proceeding.

**Bad:** `"Primary metric: <metric_name>"`
**Good:** `"Primary metric: RR_AUC (Relevance Rating AUC)"`

---

## 2. One variable at a time

The iterate loop MUST enforce changing only ONE hyperparameter or code
element per experiment run. This is the #1 lesson from prior experience
(Exp17 stacked 8 changes → -0.0044 regression, impossible to attribute).

The experimenter agent must refuse multi-variable runs. The analyst must
flag if a run changed multiple things.

---

## 3. Dead-end tracking

Every failed experiment must be recorded in `baselines/known_results.md`
with: what was tried, exact config, result, and nuance (is it absolutely
dead, or just this specific config?).

The researcher must check dead-ends before proposing. The experimenter
must refuse known dead-ends. This file is the agent's institutional memory
across sessions.

---

## 4. Tutor hints flow through

The data flow is:
```
User: /tutor "try cosine annealing"
  → experiments/tutor_hints.md (PENDING)
    → @researcher reads during /iterate
      → hypothesis includes hint (if viable)
        → @experimenter tests it
          → @analyst marks hint as TESTED (outcome)
```

This ensures user domain knowledge reaches the agent without breaking
the autonomous loop. Hints are suggestions, not commands — the agent
evaluates them against known results.

---

## 5. Smoke before commit

Any code change (not a pure hyperparameter change) must be smoke tested
before a full training run. This catches:
- Syntax errors
- Shape mismatches
- Data loading failures
- Metric computation bugs

Pure HP changes (lr, batch_size, weight_decay, etc.) can skip smoke test
since they only modify config.env.

---

## 6. Git backup

If the user has a git repo, auto-backup after every run. Experiment
results (config.env, metrics.json, notes.md, journal.md, leaderboard.csv)
are the most valuable artifact of the research process.

Never commit: .log files (too large), __pycache__/, wandb/, checkpoints/,
datasets/.

---

## 7. Guardrails are hard limits

Use PreToolUse hooks to BLOCK writes to protected files (data, eval code).
This is enforced at the tool level — even if CLAUDE.md instructions are
misunderstood, the hook prevents damage.

Use PostToolUse hooks to DETECT suspicious metric values (e.g., AUC > 0.99
probably means data leakage).

Instructions in CLAUDE.md are soft guardrails. Hooks are hard guardrails.
Both are needed.

---

## 8. Codex is additive, never required

All generated infrastructure must work fully without Codex. When
HAS_CODEX=true, Codex enhances three specific capabilities:

| Capability | Without Codex | With Codex |
|-----------|---------------|------------|
| Research stuck | Agent re-searches with different terms | `/codex:rescue` for independent opinion |
| Code review | Agent self-reviews | `/codex:review` for independent review |
| Failure diagnosis | Agent reads logs and reasons | `/codex:rescue` for independent diagnosis |

Never generate commands or instructions that DEPEND on Codex. Always
phrase Codex use as "if available" or "optional". The `/diagnose` command
must have a complete non-Codex fallback path.

---

## 9. Scaffold freely, metrics never

The Agent is ENCOURAGED to adapt the user's codebase to make auto-research
work — writing wrapper scripts, metric parsers, config adapters, smoke
test hooks, etc. These are "pipes and plumbing" that connect existing
components.

However, the Agent must NEVER:

| Forbidden action | Why |
|-----------------|-----|
| Invent or fabricate metric values | Fake data corrupts every downstream decision |
| Modify test/evaluation data | Eval integrity is the foundation of all comparisons |
| Change metric definitions or formulas | Silently redefines what "improvement" means |
| Alter eval computation logic | Could introduce bias, inflating apparent gains |
| Change data preprocessing that affects eval | Shifts the eval distribution |

**These actions require EXPLICIT user consent** — not just "the user asked
to set up auto-research" but specific, informed approval of the exact change:

```
WRONG: "I'll fix the eval script to improve results."
RIGHT: "The eval script computes F1 with micro-averaging. I could change it
        to macro-averaging which may give different numbers. Should I?
        This would affect all historical comparisons."
```

When the user explicitly approves a metric/data change:
1. Record the change in `baselines/known_results.md` with a clear WARNING
2. Note that all metrics before this change are NOT comparable
3. Re-run baseline with the new metric to establish a new comparison point

**Rule of thumb:** Agent can build the **pipes**, but must never change
**what flows through them**.
