# Example: Query-Doc AUC Optimization Project

This example shows the intake form filled out for a real project
(l3autoresearch), and the key generated files.

## Filled Intake Form

```
=== Auto-Research Project Setup ===

1. PROJECT NAME: query-doc-auc

2. BACKGROUND:
   Qwen3-0.6B model for query-document relevance classification. Three
   subtasks: RR (Relevance Rating), AC (Ad Copy), LP (Landing Page).
   Documents are compressed via Gist tokens (learnable tokens appended
   to encoder, causal attention). Encoder: Qwen3-Embedding-0.6B.

3. OPTIMIZATION TARGET:
   - Primary metric: score (composite AUC)
   - Formula: 0.4 * AUC_RR + 0.3 * AUC_AC + 0.3 * AUC_LP
   - Baseline: score = 0.9468 (RR=0.9503, AC=0.9469, LP=0.9428)
   - Target: > 0.96
   - Upper bound: uncompressed model = 0.9506 (RR=0.9536, AC=0.9490, LP=0.9481)
   - Subtask regression threshold: 0.01

4. CONSTRAINTS:
   - Protected: training data, validation data, test data
   - Max LOC: 200
   - Max run time: 2.5 hours
   - Hardware: 8x GPU, torchrun + DeepSpeed Stage 2, bf16
   - Backbone: Qwen3-0.6B (do not change)

5. TRAINING INTERFACE:
   - Command: torchrun --nproc_per_node=8 train.py --config ...
   - Config: CLI args, overridable by env vars in config.env
   - HP to search: lr, batch_size, weight_decay, warmup_ratio, epochs,
     stride, compress_method, encoder_lr, compress_lr, bce_loss_weight
   - Output: $HOME/checkpoints/<run_name>/

6. EVALUATION INTERFACE:
   - Command: python infer_impl.py --model_path $CKPT → metrics.json
   - Format: JSON with keys RR_AUC, AC_AUC, LP_AUC
   - Location: $HOME/Datasets/L3Relv2/Results/<run_name>_preds.jsonl.auc.json

7. KNOWN RESULTS:
   - Gist tokens >> mean_pool (+0.0057), settled
   - q96/ac64 >> q64/ac32 (+0.0040), settled
   - stride=16 vs 32: marginal (+0.0003)
   - Dead-ends: input reordering (-0.0071), focal loss (-0.0024),
     lr=2e-5 globally (-0.0016), proj_mlp 4x (-0.0017), 5 epochs (-0.0077)

8. HINTS:
   - Binary BCE loss as primary (aligns training with eval)
   - Query tokenization alignment (train/val mismatch)
   - Query-side compression (untested)

9. GIT:
   - Yes, git initialized
   - Remote: git@github.com:TriLoo/l3autoresearch.git
   - Branch: dev
   - Auto-backup: Yes
```

## Key Outcomes

After setup, the agent ran 8 iterations autonomously:

| Run | Change | Score | Delta |
|-----|--------|-------|-------|
| baseline | Exp9 (gist, stride=32) | 0.9468 | -- |
| bce-auxiliary | + BCE loss wt=1.0 | 0.9493 | +0.0023 |
| 2ep-bce | + 2 epochs | 0.9498 | +0.0027 |
| stride16-2ep-bce | + stride=16 | 0.9499 | +0.0031 |
| lr7e6-stride16 | + lr=7e-6 | 0.9504 | +0.0036 |

Compression gap reduced from -0.0038 to -0.0002 (95% reduction).
AC_AUC exceeded the uncompressed upper bound by +0.0007.
