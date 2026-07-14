# Labs

Runnable companions to the modules — the "clone and follow along" repo for your
audience. One directory per module; each ships the commands from the module's
🔬 section as scripts plus captured expected output.

```
labs/
  01_single_node/     # vLLM on GB10: serve + benchmark + plot tok/s vs concurrency
  02_quant_tp/        # RunPod multi-GPU: TP sizing + quant comparison table
  03_hetero/          # exo across GB10 + Mac mini
  04_glm_air/         # GLM-Air serve + launchd persist + whisper_remote wiring
  05_cluster/         # RunPod 4×H100 prototype, then 2×GB10 ConnectX bring-up
  06_prod/            # gateway + metrics + spec-decoding + NUT graceful shutdown
```

Each lab dir should contain:
- `run.sh` — the commands, idempotent where possible
- `expected_output.txt` — real captured output (for the blog + so viewers can
  self-check)
- `notes.md` — the gotchas you actually hit while recording (gold for the post)

Build these as you produce each episode — don't scaffold empty dirs ahead of
time. Start `01_single_node/` when you sit down for Module 01.
