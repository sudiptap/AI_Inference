# Module 01 — Single-node serving on the GB10

- **Runtime:** ~25 min video / ~15 min read
- **Difficulty:** ●●○
- **Prereqs:** Module 00
- **Hardware:** GB10 (Grace-Blackwell, ~128 GB unified)
- **You ship:** a real OpenAI-compatible endpoint + a throughput benchmark

## 🎬 Cold open (the hook)
> By the end of this video I'll have a ChatGPT-style API running on a box in my
> house — no cloud, no API key, my hardware. And I'll show you the exact moment
> "continuous batching" turns one lonely GPU into a server that shrugs off 64
> simultaneous users.

## 🎯 Learning objectives
After this, the viewer can:
- Install and run **vLLM** to serve a model with an OpenAI-compatible API.
- Explain **PagedAttention** and **continuous batching** and *see* their effect.
- Benchmark throughput vs concurrency and read the tokens/sec curve.
- Understand the GB10-specific wrinkles (Grace **ARM** CPU, unified memory,
  NVFP4).

## 🧠 Mental model

vLLM's whole pitch is Module 00's problem, solved:

- **PagedAttention** — instead of reserving one big contiguous KV-cache slab per
  request (wasteful, fragments memory), it pages the KV cache like an OS pages
  RAM. Fixed-size blocks, allocated on demand. Result: **2–4× more concurrent
  requests** in the same memory.
- **Continuous batching** — every decode step, finished sequences leave and
  queued ones join. No request waits for the slowest one in its batch.

```
Static batching:     [req A ====][idle....]   ← A waits for D to finish
                     [req D ==========]
Continuous batching: [req A ===]→[req E ==]    ← E slots in the instant A ends
                     [req D ==========]
```

### GB10 specifics (call these out — they trip people up)
- **Grace CPU is ARM (aarch64), not x86.** Some Python wheels differ; use
  ARM/CUDA-ARM builds. This is the #1 "why won't it install" issue.
- **Unified coherent memory** (~128 GB shared CPU+GPU). No separate "VRAM" number
  — weights + KV cache + activations all draw from the one pool. Watch it as one
  budget.
- **NVFP4** is the native 4-bit format (Module 02). At BF16 you'll fit ~30B-class
  models comfortably; 4-bit gets you to ~100B-class.

## 🔬 Hands-on lab

> Runnable version: [`labs/01_single_node/`](../labs/01_single_node/).

### 1. Environment (ARM + CUDA)
```bash
# On the GB10. Confirm the arch first — this is the gotcha.
uname -m            # expect: aarch64
nvidia-smi          # confirm Blackwell GPU + driver visible

python3 -m venv ~/venvs/vllm && source ~/venvs/vllm/bin/activate
pip install --upgrade pip
pip install vllm    # pulls the CUDA build; on ARM confirm it resolves a GPU wheel
```
📹 FILM: `uname -m` → `aarch64`. Say out loud: "this is not your laptop's x86 —
watch the wheels."

### 2. Serve a small model (get a win fast)
```bash
vllm serve meta-llama/Llama-3.1-8B-Instruct \
  --max-model-len 8192 \
  --gpu-memory-utilization 0.85
# → serves an OpenAI-compatible API on http://localhost:8000
```

### 3. Talk to it (identical to the OpenAI SDK — that's the point)
```bash
curl -s http://localhost:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"meta-llama/Llama-3.1-8B-Instruct",
       "messages":[{"role":"user","content":"Explain a KV cache in one sentence."}]}' | jq .
```
📹 FILM: the response. "That's a chatbot API. On my hardware. Zero cloud."

### 4. The money shot — benchmark concurrency
```bash
# vLLM ships a benchmark; or use the lab script.
python -m vllm.entrypoints.benchmark \
  --model meta-llama/Llama-3.1-8B-Instruct \
  --num-prompts 200 --request-rate inf   # blast it
```
Run it at concurrency 1, 8, 32, 64. Plot **tokens/sec vs concurrency**.
📹 FILM: the curve climbing hard from 1→32 then flattening. Narrate: "same GPU,
same weights — batching is doing all of this. And it flattens when the **KV
cache** runs out, exactly like Module 00 predicted."

### 5. Watch memory while you scale
```bash
watch -n0.5 nvidia-smi   # in a second pane, during the benchmark
```
📹 FILM: memory climbing with concurrency. Point at it: "weights are fixed; that
growth is KV cache."

## 💥 Gotchas
- **`pip install vllm` on aarch64** may resolve a CPU-only or missing wheel.
  Check `python -c "import torch; print(torch.cuda.is_available())"` → must be
  `True`. If not, you installed the wrong build.
- **`--gpu-memory-utilization` too high** → OOM the moment concurrency ramps
  (KV cache has no room). Start at 0.85, not 0.95.
- **`--max-model-len` too high** → each request reserves more KV budget → fewer
  concurrent users. Tune it to your real prompt lengths.
- **This port fights your other services.** Your whisper_remote uses 5050; pick a
  clean port for vLLM and mind the launchd service if it's running.

## 🔁 Recap + one-liner
- vLLM = PagedAttention (memory efficiency) + continuous batching (throughput),
  behind an OpenAI-compatible API.
- On the GB10, mind **ARM wheels** and treat the ~128 GB as **one** budget.
- The throughput-vs-concurrency curve is Module 00's theory made visible.

> **You don't need the cloud to have "the API." You need vLLM and a box you own.**

## ❓ Audience quiz
1. Your endpoint is fast for 1 user but OOMs at 40. Which flag do you reach for
   first, and what's physically running out?
2. Why is vLLM's API OpenAI-compatible on purpose — what does that unlock for the
   rest of your stack?
3. You install vLLM on the GB10 and generation is bizarrely slow / falls back to
   CPU. What's the first thing to check?

<details><summary>Answers</summary>

1. Lower `--gpu-memory-utilization` / `--max-model-len` — you're out of **KV
   cache** headroom, not weights. 2. Any tool built for the OpenAI SDK (agents,
   your whisper_remote router, LangChain, etc.) points at your box by changing
   only the `base_url` — zero code rewrite, full sovereignty. 3.
   `torch.cuda.is_available()` — on **aarch64** it's easy to land a CPU-only
   wheel; confirm the CUDA-ARM build.
</details>
