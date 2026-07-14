# Module 02 — Quantization + tensor parallelism (RunPod)

- **Runtime:** ~28 min / ~16 min read
- **Difficulty:** ●●○
- **Prereqs:** Modules 00–01
- **Hardware:** RunPod — a **2×** then **4×** H100/A100 pod
- **You ship:** a 70B model served across multiple GPUs; a quant-quality/speed table

## 🎬 Cold open (the hook)
> A 70B model is ~140 GB at full precision. No single GPU here holds it. Two
> tricks fix that — make the numbers smaller, and cut the model in half across
> two GPUs. Today we do both, and measure exactly what each costs you.

## 🎯 Learning objectives
- Explain the quant ladder — **BF16 → FP8 → NVFP4/MXFP4 → INT4 (AWQ/GPTQ) →
  GGUF** — and the quality/throughput/memory tradeoffs.
- Explain **tensor parallelism (TP)**: how a single layer's matmuls split across
  GPUs and why it needs an **all-reduce every layer** (→ interconnect matters).
- Serve a model with `--tensor-parallel-size N` and read the scaling.
- Know when TP helps and when the **all-reduce over a slow link** kills you.

## 🧠 Mental model

**Quantization** = store weights in fewer bits. Memory and bandwidth drop
~linearly with bit-width; decode (memory-bound!) gets faster. Quality degrades
gently until it doesn't. NVFP4 is the GB10's native 4-bit; AWQ/GPTQ are the
common NVIDIA-GPU 4-bit paths; GGUF is the llama.cpp/CPU-friendly family.

**Tensor parallelism** splits *within* a layer: the big weight matrices are cut
column-/row-wise across GPUs, each does its slice, then an **all-reduce** merges
partial results — **every layer, every token**.

```
        GPU0            GPU1
     [W left half]  [W right half]     ← each computes a partial output
             \          /
            all-reduce (sum/concat)     ← happens 2× per transformer block
                  ↓
             full activation
```

> 🔑 TP trades memory for **communication**. On NVLink it's nearly free; over
> Ethernet the all-reduce dominates and you go *slower* than one GPU. This is why
> TP is an *intra-node* technique — and the setup for Module 03's contrast.

## 🔬 Hands-on lab
1. RunPod: launch a **2×H100** pod (this is why we rent — GB10 is one GPU, can't
   teach TP). `nvidia-smi topo -m` to see NVLink.
2. Serve at full precision, TP=2: `vllm serve <70B> --tensor-parallel-size 2`.
3. Serve a **quantized** variant (FP8 / AWQ). Compare memory + tokens/sec.
4. 📹 FILM: `nvidia-smi` showing the model spread across both GPUs; a table of
   BF16 vs FP8 vs AWQ (memory, tok/s, a quality spot-check on the same prompts).
5. Go to **4×**, TP=4. Plot scaling — note it's **sub-linear** (all-reduce tax).

## 💥 Gotchas
- TP=N requires N that divides the attention heads; odd counts fail.
- Cross-node TP over Ethernet = disaster; keep TP inside one NVLink island.
- Aggressive INT4 can wreck a model on reasoning/code even when perplexity looks
  fine — always spot-check *your* tasks, not just a benchmark number.

## 🔁 Recap + one-liner
- Quantization buys memory + decode speed for graceful quality loss.
- TP buys capacity by splitting layers, paid for in per-layer **all-reduce**.

> **Quantization shrinks the model; tensor parallelism splits it. One is cheap
> everywhere, the other is only cheap over a fast wire.**

## ❓ Audience quiz
1. Why does 4-bit quantization speed up *decode* specifically (tie it to Module 00)?
2. You run TP=2 on two GPUs connected only by Ethernet and it's slower than one
   GPU. Why?
3. Perplexity barely moved after INT4 but your code-gen got dumber. What
   happened and how do you catch it?

<details><summary>Answers</summary>

1. Decode is memory-**bandwidth**-bound; fewer bits per weight = less to read
   per token = faster. 2. TP all-reduces every layer; Ethernet latency/bandwidth
   makes that communication dominate compute. 3. Quantization error hits
   sensitive weights; aggregate perplexity hides task-specific collapse — spot-
   check your actual tasks.
</details>
