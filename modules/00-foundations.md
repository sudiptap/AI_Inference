# Module 00 — Foundations: what inference actually *is*

- **Runtime:** ~18 min video / ~10 min read
- **Difficulty:** ●○○
- **Prereqs:** you know what a transformer and attention are
- **Hardware:** none (whiteboard + laptop)
- **You ship:** the mental model the whole season rests on

## 🎬 Cold open (the hook)
> You already know how a transformer *learns*. But almost nobody can explain why
> generating token #500 is basically free while token #1 is expensive — or why
> your GPU spends most of inference *waiting*, not computing. That gap is the
> whole field of serving. Let's close it.

## 🎯 Learning objectives
After this, the viewer can:
- Split inference into **prefill** and **decode** and say why they have opposite
  performance profiles.
- Explain the **KV cache**: what it stores, why it exists, and why it — not the
  weights — is what fills your VRAM at scale.
- State the two bottlenecks (**compute-bound prefill**, **memory-bandwidth-bound
  decode**) and predict which one a workload hits.
- Explain why **batching** is the single biggest throughput lever, and why naive
  batching wastes the GPU.

## 🧠 Mental model

**Training answers:** "given a whole sequence, what are the gradients?" — one big
parallel pass. **Inference answers:** "given everything so far, what's the *next*
token?" — over and over, one token at a time. That autoregressive loop is where
all the weirdness comes from.

### Prefill vs decode

```
PROMPT: "The capital of France is"          GENERATION: " Paris" "." <eos>
        └──────── prefill ────────┘         └──────── decode ────────┘
   all tokens processed IN PARALLEL         one token per forward pass
   → big matmuls, GPU compute-bound         → tiny matmuls, GPU bandwidth-bound
```

- **Prefill** (processing the prompt): every prompt token goes through the model
  at once. Huge, dense matrix multiplies. The GPU's *compute* (FLOPs) is the
  limit. This is the "expensive first token" — **TTFT (time to first token)**.
- **Decode** (generating): you produce **one token at a time**, feeding it back
  in. Each step is a *tiny* matmul (batch of 1 token). The GPU can't stay busy —
  it's waiting to *read the weights from memory*. This is **memory-bandwidth-
  bound**, and it sets your **tokens/sec**.

> 🔑 The counterintuitive punchline: during decode your expensive GPU is mostly
> **idle on compute**, starved by memory bandwidth. Everything in serving —
> batching, quantization, speculative decoding — is a trick to fix that.

### The KV cache (the star of the season)

Attention at step *t* needs the Keys and Values of **every previous token**.
Recomputing them each step would make generation O(n²) and quadratically slow.
So we **cache** them:

```
step 1: compute K,V for token 1                    → store
step 2: compute K,V for token 2 only, reuse 1      → store   (not recompute 1!)
step 3: compute K,V for token 3 only, reuse 1–2    → store
...
```

That cache is the **KV cache**. Consequences that dominate the rest of the season:

- KV cache size = `2 × layers × kv_heads × head_dim × seq_len × batch × bytes`.
  It grows **linearly with context length and batch size**.
- For long contexts and many users, **the KV cache is bigger than the model
  weights.** This is why "the model fits in 128 GB" isn't the whole story — you
  need room for weights **plus** everyone's KV cache.
- Managing this memory well is literally what made vLLM famous (**PagedAttention**,
  Module 01).

📹 FILM: draw the KV cache filling up as tokens stream. Then show the size
formula and plug in real numbers (e.g. 128 users × 8k context) — watch it dwarf
a 7B model's weights.

### Why batching is everything

Because decode is memory-bound, loading the weights once to serve **one** token
is wasteful — you paid the bandwidth cost anyway. So load them once and compute
**many** sequences' next-tokens together. Throughput scales with batch size
*almost for free* until you run out of KV-cache memory.

```
batch=1  : read all weights, do 1 token   → terrible $/token
batch=64 : read all weights, do 64 tokens → ~64× throughput, same weight-read
```

The catch: requests arrive at different times and finish at different lengths.
**Static** batching stalls (fast requests wait for slow ones). The fix is
**continuous batching** — swap finished sequences out and new ones in every step.
That's Module 01's headline feature.

## 🔬 Hands-on lab (light — this module is conceptual)

Make the abstraction concrete with a 5-line experiment on any laptop with an API
or a tiny local model:

1. Time a request with a **short** prompt, long generation.
2. Time a request with a **very long** prompt, short generation.
3. Compare TTFT vs total time. See prefill cost show up in #2's TTFT and decode
   cost show up in #1's total.

📹 FILM: the two timings side by side. The long-prompt request has a big pause
*before* the first token (prefill); the long-generation one streams steadily
(decode). You can *see* the two regimes.

## 💥 Gotchas
- "Bigger GPU = faster generation" — only for prefill and for fitting more batch.
  Single-stream decode speed is capped by **memory bandwidth**, not FLOPs. An
  H100 isn't 5× a 4090 at batch-1 decode.
- People size hardware by model weights and forget the **KV cache**. Under load,
  that's the memory that OOMs you.

## 🔁 Recap + one-liner
- Inference = a one-token-at-a-time loop → prefill (compute-bound) + decode
  (bandwidth-bound).
- The **KV cache** trades memory for avoiding recomputation, and it's what
  actually fills your VRAM at scale.
- **Batching** is the master throughput lever because decode is memory-bound.

> **Serving is the art of keeping a memory-starved GPU busy. Every trick in this
> season is a variation on that one sentence.**

## ❓ Audience quiz
1. You send a 4,000-token prompt and ask for 10 tokens back. Which phase
   dominates latency, and which hardware spec matters most?
2. Two setups have identical GPUs. One serves 1 user, one serves 50. Why does the
   50-user box get *more total tokens/sec* out of the same silicon?
3. You have 128 GB and a model with 60 GB of weights. Why can you *not* assume
   you can serve 68 GB worth of concurrent requests?

<details><summary>Answers</summary>

1. **Prefill** dominates (4k tokens processed, only 10 generated) → **compute
   (FLOPs)** and TTFT. 2. **Continuous batching**: weights are read from memory
   once per step and amortized across 50 sequences — decode is memory-bound, so
   the extra compute is nearly free. 3. The remaining ~68 GB must hold the
   **KV cache** for all in-flight requests (grows with context × batch), plus
   activation/framework overhead — it fills far faster than "68 GB of prompts."
</details>
