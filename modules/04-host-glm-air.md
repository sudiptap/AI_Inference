# Module 04 — Host GLM-4.5-Air locally (the first sovereign deployment)

- **Runtime:** ~26 min / ~15 min read
- **Difficulty:** ●●○
- **Prereqs:** Modules 00–02
- **Hardware:** single GB10
- **You ship:** a real GLM-class endpoint on your hardware, wired into a real app

## 🎬 Cold open (the hook)
> Everything so far was practice with borrowed models. Today we host a **real,
> frontier-lineage model — GLM-4.5-Air, ~106B parameters — on one box in my
> house**, and point a real application at it. This is the payoff of the season's
> first half.

## 🎯 Learning objectives
- Understand **Mixture-of-Experts (MoE)**: why GLM-Air is ~106B params but only
  activates ~12B per token, and what that means for memory vs speed.
- Serve a 4-bit MoE on the GB10 within the ~128 GB budget (weights + KV cache).
- Turn it into a **persistent, sovereign endpoint** (not a foreground process).
- Wire it into your **whisper_remote** voice-intent router as the LLM fallback —
  closing the loop between this curriculum and a shipping project.

## 🧠 Mental model — MoE

A dense model runs *all* weights per token. An MoE model has many "expert" FFNs
and a **router** that picks a few per token:

```
token → router → [expert 3] [expert 17]  (top-k of, say, 128 experts)
                  only these fire → ~12B "active" params of the ~106B total
```

Consequences:
- **Memory** is set by *total* params (all experts must be resident) → ~106B
  → ~55–65 GB at 4-bit. Fits the GB10.
- **Compute/speed** is set by *active* params (~12B) → fast decode for the size.
- Serving adds **expert routing** and (across nodes) **expert parallelism** —
  the seed of Module 05.

> 🔑 MoE is why "hosting a 100B+ model at home" is even plausible: you pay 100B
> in *memory* but only 12B in *compute per token*.

## 🔬 Hands-on lab
1. Pull GLM-4.5-Air (4-bit / NVFP4 or AWQ build). Confirm weight footprint.
2. Serve on the GB10 with vLLM/SGLang; tune `--max-model-len` /
   `--gpu-memory-utilization` for KV headroom (Module 01 skills).
3. 📹 FILM: `nvidia-smi` showing ~60 GB weights + KV growing; a real GLM chat.
4. **Persist it:** wrap as a launchd service (mirror your whisper_remote
   `install-service.sh` pattern) so it survives reboots. Mind port conflicts
   with 5050.
5. **Integrate:** point `src/voice/` LLM fallback at
   `http://<gb10>:8000/v1` (OpenAI-compatible → base_url swap). 📹 FILM: a voice
   command resolved by *your* locally-hosted GLM.

## 💥 Gotchas
- MoE memory is dominated by experts you rarely fire — you still pay for all of
  them. Don't size by "active params."
- Some engines need MoE-specific flags/kernels; a dense-model config may silently
  misroute or underperform. Verify the router is active.
- Persisted service + `~/Documents` TCC rule: keep the *service* out of TCC-
  protected folders (your existing whisper_remote gotcha applies here too).

## 🔁 Recap + one-liner
- MoE decouples memory (total params) from speed (active params) — the reason a
  100B model serves on one GB10.
- OpenAI-compatibility means integration is a `base_url` change.

> **You now own a frontier-lineage model end to end. The API key is a machine in
> your house.**

## ❓ Audience quiz
1. GLM-Air is ~106B params but "12B active." Which number sets your memory
   requirement, and which sets your tokens/sec?
2. Why does swapping your app from a cloud LLM to this one require almost no code
   change?
3. Why can't you shrink memory by "only loading the experts you use"?

<details><summary>Answers</summary>

1. Total (~106B) sets **memory**; active (~12B) sets **speed**. 2. Both speak the
   OpenAI Chat Completions API — change `base_url` (and key), done. 3. The router
   can pick *any* expert for *any* token; all experts must be resident, so you
   pay full total-param memory.
</details>
