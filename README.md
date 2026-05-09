# meta-autoresearch

A Claude Code / OpenClaw skill that generates autonomous ML research
infrastructure from a project description.

## What it does

Given a user's ML project (with training and eval scripts), this skill
generates a complete scaffold that lets an AI agent independently run:

```
literature search -> hypothesis -> implement -> train -> evaluate -> analyze -> decide -> repeat
```

## Generated output

```
CLAUDE.md               Agent task book (goal, constraints, loop, guardrails)
.claude/agents/         3 sub-agents (researcher, experimenter, analyst)
.claude/commands/       10 slash commands (/iterate, /run, /tutor, ...)
.claude/settings.json   Hooks for file protection + anomaly detection
baselines/              Baseline tracking + institutional memory
experiments/            Journal, leaderboard, run directories, tutor hints
scripts/                Pipeline, run creation, comparison, git backup
```

## Quick start

1. Install the skill in Claude Code or OpenClaw
2. Open your ML project directory
3. Tell Claude: "set up autonomous research for this project"
4. Answer the intake form (project background, metrics, constraints)
5. Use the generated scaffold:
   ```
   /status               # see baseline
   /tutor "try lr=3e-4"  # inject a direction
   /iterate              # run autonomous loop
   ```

## Features

- **10 slash commands**: iterate, run, smoke, analyze, search, diagnose, status, retro, backup, tutor
- **3 sub-agents**: researcher (literature + HP search), experimenter (implement + run), analyst (analyze + track)
- **Tutor hints**: user injects domain knowledge via `/tutor`, agent incorporates in research phase
- **Codex integration**: optional GPT-5.4 for second opinions, code review, failure diagnosis
- **Git backup**: auto-commit after each experiment run
- **Guardrails**: hooks block protected file modification; detect suspicious metrics
- **Dead-end tracking**: every failure recorded to prevent repetition

## Skill structure

```
meta-autoresearch/
  plugin.json
  skills/
    auto-research/
      SKILL.md                       Main skill definition
      references/
        intake-form.md               User input template
        file-tree.md                 Target directory structure
        claude-md-template.md        CLAUDE.md generation template
        agent-templates.md           Sub-agent templates
        command-templates.md         Slash command templates
        script-templates.md          Pipeline script templates
        supporting-files.md          Baselines, journal, settings templates
        verification-checklist.md    Post-generation verification
        principles.md                8 key generation principles
      examples/
        query-doc-auc-example.md     Real-world example (l3autoresearch)
      assets/
        quick-reference-card.md      Post-setup reference card
      scripts/
        detect_env.sh                Detect Codex + Git availability
```

## License

MIT
