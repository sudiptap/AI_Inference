# Module 03 — Heterogeneous multi-node (GB10 + Mac mini)

- **Runtime:** ~24 min / ~14 min read
- **Difficulty:** ●●●
- **Prereqs:** Modules 00–02
- **Hardware:** GB10 (CUDA) + Mac mini (Apple Silicon/MLX), same LAN
- **You ship:** one model running *split across two different machines*

## 🎬 Cold open (the hook)
> An NVIDIA box and a Mac, different chips, different memory, talking over my home
> Wi-Fi — running *one* model together. This is the messy, real-world version of
> distributed inference, and it teaches the lesson TP can't: **the network is the
> enemy.**

## 🎯 Learning objectives
- Explain **pipeline parallelism (PP)**: split the model by *layers* across nodes
  (node A: layers 0–N, node B: layers N+1–end), activations flow between them.
- Contrast PP vs TP: PP sends *far less* data across the link (once per node
  boundary, not every layer) → tolerant of slow interconnects.
- Run **exo** (or `llama.cpp` RPC) across GB10 + Mac mini.
- Measure the network bottleneck and reason about when multi-node is worth it.

## 🧠 Mental model

```
TP (Module 02): every layer split across GPUs, all-reduce each layer → chatty
PP (this module): layers 0–19 → NODE A ──activations──▶ NODE B → layers 20–39
                  one handoff per boundary → sips bandwidth, tolerates Ethernet
```

**exo** discovers peers on the LAN and shards a model across them by memory,
running the right backend per node (**MLX** on the Mac, **CUDA** on the GB10).
It's the cleanest answer to "I have mismatched hardware."

> 🔑 The lesson of the season: **PP is bandwidth-friendly, TP is bandwidth-
> hungry.** You use TP *inside* a fast node and PP *between* nodes. Module 05's
> cluster combines both.

## 🔬 Hands-on lab
1. Install exo on GB10 and Mac mini; put them on the same LAN.
2. Launch — exo auto-discovers and shards a model across both.
3. 📹 FILM: exo's topology view showing layers split across two machines; a chat
   response whose compute physically spanned both.
4. Benchmark tok/s: single GB10 vs GB10+Mac. Then throttle the network (or switch
   Wi-Fi→Ethernet) and re-measure.
5. 📹 FILM: the throughput **cliff/gain** as the link speed changes. Name the
   bottleneck.

## 💥 Gotchas
- Adding a slow node can make things **slower** — the pipeline runs at the pace
  of its slowest stage + the link. Multi-node is for models that *don't fit*,
  not for speeding up ones that do.
- Wi-Fi jitter shows up as latency variance; wire it if you can.
- Mixed backends (MLX vs CUDA) mean quant formats differ per node — mind
  compatibility.

## 🔁 Recap + one-liner
- Pipeline parallelism splits by layers; cheap on bandwidth; ideal across nodes.
- exo makes heterogeneous (Mac + NVIDIA) clusters trivial to stand up.

> **Split *within* a node with TP; split *between* nodes with PP. The wire
> decides which you can afford.**

## ❓ Audience quiz
1. Why does pipeline parallelism survive a slow network when tensor parallelism
   doesn't?
2. You add the Mac mini and tok/s *drops*. Give two plausible reasons.
3. When is multi-node inference the *wrong* choice?

<details><summary>Answers</summary>

1. PP crosses the link once per node boundary (small activation tensors); TP
   all-reduces every layer. 2. The Mac stage is slower than the GB10 stage
   (pipeline runs at slowest stage), and/or link latency dominates the handoff.
   3. When the model already fits on one node — you add communication overhead
   for no capacity gain.
</details>
