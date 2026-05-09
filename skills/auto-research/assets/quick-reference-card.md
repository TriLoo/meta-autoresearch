# Auto-Research Quick Reference Card

Print this after setup completes. Replace placeholders with actual values.

```
================================================================
  AUTO-RESEARCH SCAFFOLD — {PROJECT_NAME}
================================================================

  Baseline:  score = {BASELINE_SCORE}
  Target:    score > {TARGET_SCORE}
  Gap:       {GAP_DESCRIPTION}

  Metric:    {SCORE_FORMULA}

----------------------------------------------------------------
  COMMANDS
----------------------------------------------------------------
  /iterate                Run full autonomous loop
  /status                 Show current state
  /tutor "hint"           Inject direction for agent
  /search "topic"         Search literature / HP strategies
  /run <run_id>           Launch experiment
  /smoke <run_id>         Quick sanity test
  /analyze <run_id>       Analyze completed run
  /diagnose "problem"     Root-cause diagnosis
  /retro                  Failure retrospective
  /backup "msg"           Git commit + push

----------------------------------------------------------------
  AGENTS
----------------------------------------------------------------
  @researcher             Literature + HP search + tutor hints
  @experimenter           Implement + run one hypothesis
  @analyst                Analyze results + update leaderboard

----------------------------------------------------------------
  KEY FILES
----------------------------------------------------------------
  baselines/current_best.json    Current best config + metrics
  baselines/known_results.md     Experiment history + dead-ends
  experiments/journal.md         Append-only experiment log
  experiments/leaderboard.csv    Sortable rankings
  experiments/tutor_hints.md     User direction hints

----------------------------------------------------------------
  WORKFLOW
----------------------------------------------------------------
  1. /status              Check where we are
  2. /tutor "try X"       (optional) Suggest a direction
  3. /iterate             Let the agent research + experiment
  4. /backup              Save to GitHub
  5. Repeat!

================================================================
```
