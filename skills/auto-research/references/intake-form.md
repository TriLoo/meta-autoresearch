# Intake Form — Auto-Research Project Setup

Present this form to the user. All fields are required unless marked (optional).

```
=== Auto-Research Project Setup ===

1. PROJECT NAME:
   Short identifier, e.g. "query-doc-auc", "image-classifier", "ner-model"

2. BACKGROUND (2-5 sentences):
   What does the model do? What data does it use? What architecture?
   Example: "Qwen3-0.6B for query-document relevance classification.
   3 subtasks (RR, AC, LP). Documents compressed via Gist tokens."

3. OPTIMIZATION TARGET:
   - Primary metric name(s): e.g. "AUC", "F1", "accuracy", "BLEU"
   - Score formula (if composite): e.g. "0.4*RR_AUC + 0.3*AC_AUC + 0.3*LP_AUC"
   - Current baseline value: e.g. "score = 0.9468"
   - Target value: e.g. "> 0.96"
   - Upper bound (optional): e.g. "uncompressed model = 0.9506"
   - Subtask regression threshold: e.g. "no subtask drops > 0.01"

4. CONSTRAINTS:
   - Files NOT to modify: e.g. "training data at /path/to/data.json, eval data"
   - Max LOC per change: default 200
   - Max run time per experiment: e.g. "2.5 hours"
   - Hardware: e.g. "8x A100 80GB, DeepSpeed Stage 2, bf16"
   - Backbone model: e.g. "Qwen3-0.6B (do not change)"
   - Other constraints: any project-specific limits

5. TRAINING INTERFACE:
   - Command: e.g. "torchrun --nproc_per_node=8 train.py --config ..."
   - Config mechanism: "CLI args" / "config.yaml" / "env vars" / "config.env sourced by shell script"
   - Key hyperparameters to search (list ALL tunable knobs):
     e.g. "lr, batch_size, weight_decay, warmup_ratio, epochs, stride,
           compress_method, num_labels, encoder_lr, compress_lr"
   - Training output: e.g. "checkpoint saved to $HOME/checkpoints/<run_name>/"
   - Logging: e.g. "wandb" / "tensorboard" / "stdout"

6. EVALUATION INTERFACE:
   - Command: e.g. "python eval.py --model_path $CKPT --data $VAL → metrics.json"
   - Metric output format: "JSON" / "CSV" / "stdout key=value"
   - Metric key names: e.g. '{"RR_AUC": 0.95, "AC_AUC": 0.94, "LP_AUC": 0.94}'
   - Output location: e.g. "$HOME/results/<run_name>_metrics.json"

7. KNOWN RESULTS (optional):
   - Prior experiments with results (any format — tables, notes, JSON)
   - Known dead-ends: things that DON'T work (with evidence)
   - Known effective directions: what HAS improved the metric

8. HINTS / DIRECTIONS (optional):
   - Promising ideas to explore first
   - Literature pointers (paper names, arxiv IDs)
   - Architecture-specific advice
   - Domain knowledge the agent should consider

9. GIT REPO (optional):
   - Is the project in a git repo? Y/N
   - Remote URL: e.g. "git@github.com:user/repo.git"
   - Branch: e.g. "dev" / "main"
   - Auto-backup after each run? Y/N

10. SCAFFOLD ADAPTATION PREFERENCE:
    If your codebase has gaps (e.g., eval outputs plain text instead of JSON,
    no unified run script, no smoke test support), the Agent can write wrapper
    scripts to adapt things for auto-research. Choose one:

    - [A] FULL AUTO (Recommended): Agent creates wrappers, parsers, adapters
      without asking. It will NEVER modify your metrics, test data, or eval
      logic — only the plumbing around them.
    - [B] ASK FIRST: Agent proposes each adaptation and waits for approval.
    - [C] HANDS OFF: Agent only generates auto-research files (CLAUDE.md,
      agents, commands) but doesn't touch your existing code at all.

    NOTE: Regardless of this choice, the Agent will NEVER:
    - Invent or fabricate metric values
    - Modify test/evaluation data
    - Change metric definitions or scoring logic
    These actions require your EXPLICIT, INFORMED approval every time.
```
