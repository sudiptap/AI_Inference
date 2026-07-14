# Self-Hosted Distributed Inference — A Curriculum

> Building the skill of running LLM inference on **your own hardware**, at scale,
> across multiple machines — and teaching it publicly (YouTube / blog).
>
> Thesis (the Karp point): the durable edge isn't the model, it's **owning the
> inference stack**. Anyone can call an API. Few can stand up a 350B-parameter
> MoE across a cluster they control. This curriculum builds that muscle.

---

## Who this is for

- **You (author/teacher):** comfortable with transformers, attention, and the
  training-time story. This curriculum is deliberately about the *other half* —
  what happens at **generation time**, and how that changes when the model no
  longer fits on one device.
- **Your audience:** ML-literate builders who've used APIs and want to self-host.
  Assumes they know what a transformer is; does **not** assume they know what a
  KV cache, PagedAttention, or tensor-parallel all-reduce is.

## The hardware we teach on

| Node | Role in the curriculum |
|---|---|
| **GB10** (Grace-Blackwell, ~128 GB unified, ConnectX-7) | Primary local box. Single-node serving → half of a 2-node cluster. |
| **Mac mini** (Apple Silicon, MLX) | The *heterogeneous* node — proves inference across mismatched hardware. |
| **RunPod** (rented H100/A100) | Multi-GPU classroom + "try before you buy" for the big model. |
| **neuron / cortex** (lab boxes, UPS-backed) | Orchestration, gateway, monitoring. |

## The target model

We build toward hosting a **GLM-class MoE** on hardware we own:

- **GLM-4.5-Air** (~106B params, ~12B active) — fits **one GB10** at 4-bit. *Module 04.*
- **Full GLM** (GLM-4.6 ≈ 357B / 32B active, or whatever's current) — needs
  **two clustered GB10s** (256 GB) or a RunPod pod. *Module 05.*

> The exact checkpoint will change (there was no "GLM 5.2" at time of writing).
> The **skill is checkpoint-independent** — we plan by size class, not name.

---

## Module map (each module = one episode)

| # | Module | Teaches | Hardware | Ships |
|---|---|---|---|---|
| 00 | [Foundations: what inference *is*](modules/00-foundations.md) | prefill vs decode, KV cache, why serving ≠ training | any | mental model |
| 01 | [Single-node serving](modules/01-single-node-serving.md) | vLLM, continuous batching, OpenAI API, benchmarking | GB10 | a real endpoint |
| 02 | [Quantization + tensor parallelism](modules/02-quantization-and-tp.md) | FP8/NVFP4/AWQ, splitting a model across GPUs | RunPod | 70B on 2–4 GPUs |
| 03 | [Heterogeneous multi-node](modules/03-heterogeneous-multinode.md) | pipeline parallelism, exo, the network bottleneck | GB10 + Mac mini | split model over LAN |
| 04 | [Host GLM-Air locally](modules/04-host-glm-air.md) | MoE serving, real deployment, wiring into an app | GB10 | sovereign endpoint |
| 05 | [Cluster for the full GLM](modules/05-cluster-full-glm.md) | expert parallelism, 2-node ConnectX cluster | 2×GB10 / RunPod | 357B, self-hosted |
| 06 | [Production & sovereignty](modules/06-production-ops.md) | gateway, monitoring, spec-decoding, UPS-aware ops | full lab | always-on lab LLM |

Recommended pace: **one module per 1–2 weeks** = a ~7-episode season.

---

## How each module is structured (the teaching template)

Every module file follows the same skeleton so you can film/write against it
consistently. See [teaching/MODULE_TEMPLATE.md](teaching/MODULE_TEMPLATE.md).

1. **Cold open / hook** — the one sentence that earns the click.
2. **Learning objectives** — what the viewer can *do* after.
3. **Mental model** — the concept, with an analogy and a diagram to draw.
4. **Hands-on lab** — exact commands, expected output, "film this" markers.
5. **Gotchas** — what will actually break (the retention-gold moments).
6. **Recap + one-liner** — the tweetable takeaway.
7. **Audience quiz** — 3 questions to end the episode / pin as a comment.

Labs live in [`labs/`](labs/) as runnable scripts so viewers can `git clone`
and follow along.

---

## Production workflow

See [teaching/PRODUCTION.md](teaching/PRODUCTION.md) for the YouTube/blog
playbook: episode arc, screen-recording the labs, thumbnails, titles, and how to
turn each module into both a video and a written post from the same source.

## Author's own progress tracker

- [ ] 00 Foundations — *drafted*
- [ ] 01 Single-node serving — *drafted*
- [ ] 02 Quantization + TP
- [ ] 03 Heterogeneous multi-node
- [ ] 04 Host GLM-Air
- [ ] 05 Cluster full GLM
- [ ] 06 Production ops
