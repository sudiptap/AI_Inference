# Module 05 — Cluster two GB10s for the full GLM (the capstone)

- **Runtime:** ~30 min / ~18 min read
- **Difficulty:** ●●●
- **Prereqs:** Modules 00–04
- **Hardware:** 2×GB10 over ConnectX (validate first on RunPod 4×H100)
- **You ship:** a ~357B-class GLM MoE served entirely on hardware you own

## 🎬 Cold open (the hook)
> The full model is ~200 GB in 4-bit. One GB10 holds 128. So I bolt two together
> with a 200 Gb link into a single 256 GB brain — and serve a 357-billion-
> parameter model with no cloud in the loop. This is the sovereignty thesis, made
> real.

## 🎯 Learning objectives
- Explain **expert parallelism (EP)**: distribute an MoE's experts across nodes so
  each holds a subset; the router dispatches tokens to whichever node owns the
  chosen expert.
- Combine parallelism dims: **TP inside a node, PP/EP across nodes** — the full
  toolkit.
- Set up a **2-node GB10 cluster** over ConnectX-7 (RDMA), pool memory, serve.
- De-risk the purchase: **prototype the identical topology on RunPod** first.

## 🧠 Mental model

```
        NODE A (GB10, 128GB)          NODE B (GB10, 128GB)
        experts 0–63 + layers         experts 64–127 + layers
                   \                     /
              ConnectX-7 200Gb RDMA (the reason this works)
        token routed to expert 91 → dispatched to NODE B, result returned
```

- **EP** spreads the memory-hungry experts across nodes → total 256 GB pool.
- **All-to-all** token dispatch replaces TP's all-reduce as the comms pattern —
  bandwidth-heavy, which is *why NVIDIA gave the GB10 a 200 Gb ConnectX NIC*.
  Ethernet would not cut it; this is the hardware lesson of the module.

> 🔑 Everything converges here: memory (why 2 nodes), MoE (what EP distributes),
> interconnect (why ConnectX not Ethernet), quantization (why 4-bit fits in 256).

## 🔬 Hands-on lab
**Phase A — de-risk on RunPod (cheap, do this first):**
1. Launch **4×H100** (~320 GB). Serve the full GLM with vLLM/SGLang using TP+EP.
2. 📹 FILM: the 357B model loading across 4 GPUs; a real completion; tok/s.
3. Decide: is the full model worth a second GB10? (This is the honest buy/no-buy
   moment — great content.)

**Phase B — the local cluster (if you commit):**
4. Cable 2×GB10 over ConnectX; verify RDMA (`ibstat`/`nvidia-smi topo`).
5. Bring up the cluster (vLLM Ray backend or SGLang multi-node); shard weights +
   experts across both.
6. 📹 FILM: `nvidia-smi` on *both* boxes showing ~100 GB each; one chat spanning
   two machines you own.
7. Benchmark local cluster vs RunPod — the sovereignty-vs-convenience tradeoff,
   quantified.

## 💥 Gotchas
- **EP all-to-all is bandwidth-bound.** On anything slower than the ConnectX link
  it collapses — do not attempt this over the house LAN.
- Multi-node bring-up (Ray/NCCL/RDMA) is fiddly: NIC config, matched software
  versions, firewall. Budget a whole session; narrate the debugging (retention
  gold).
- Weight sharding for a specific GLM checkpoint may need engine-specific configs;
  verify the exact model is supported by your engine version.

## 🔁 Recap + one-liner
- Expert parallelism distributes MoE experts across nodes; the router dispatches
  tokens all-to-all.
- Fast interconnect (ConnectX/RDMA) is the enabling piece — the whole reason the
  GB10 is *designed* to pair.

> **Two boxes, one 256 GB brain, a 357B model, zero cloud. That's owning the
> stack — the thing the whole season was about.**

## ❓ Audience quiz
1. Why do you distribute *experts* across the two nodes rather than just doing
   tensor parallelism across them?
2. Why is a 200 Gb ConnectX link non-negotiable here when Module 03's pipeline
   setup tolerated Wi-Fi?
3. What's the argument for *still* renting RunPod even after the cluster works?

<details><summary>Answers</summary>

1. Experts are the memory hogs; EP spreads memory with far less cross-node
   traffic than layer-wise TP all-reduce at this scale. 2. EP's all-to-all
   token dispatch is bandwidth-heavy every token; PP (Module 03) crosses the link
   once per boundary. 3. Elastic burst capacity, trying models before buying
   hardware, and A/B against your local numbers.
</details>
