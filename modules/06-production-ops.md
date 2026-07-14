# Module 06 — Production & sovereignty (the always-on lab LLM)

- **Runtime:** ~22 min / ~13 min read
- **Difficulty:** ●●○
- **Prereqs:** Modules 00–05
- **Hardware:** full lab (GB10(s), neuron/cortex, UPS)
- **You ship:** an always-on, monitored, resilient LLM your other services call

## 🎬 Cold open (the hook)
> A model that runs is a demo. A model that runs *at 3am when you're asleep, on
> battery through a power flicker, behind one clean URL for every app you own* —
> that's infrastructure. Today we make it infrastructure.

## 🎯 Learning objectives
- Put a **gateway** in front (one URL, routing, auth, rate limits) so every app
  targets a stable endpoint.
- **Monitor** what matters: tokens/sec, **TTFT**, queue depth, GPU/mem, errors.
- Add **speculative decoding** for latency (small draft model proposes, big model
  verifies) and know its tradeoff.
- Make it **resilient**: health checks, auto-restart, and **UPS-aware graceful
  shutdown** (tie into your existing NUT setup on neuron/cortex).

## 🧠 Mental model

```
apps (whisper_remote, agents, blog) ─▶ GATEWAY (neuron) ─▶ vLLM on GB10 cluster
                                          │  auth, rate-limit, route, log
                                          └─▶ metrics ─▶ dashboard + alerts
```

- **Gateway** decouples clients from backends — swap/upgrade the model without
  touching a single app (they only know the gateway URL).
- **Observability** turns Module 00's theory into live gauges: watch TTFT
  (prefill health) and tok/s (decode health) separately.
- **Speculative decoding**: a cheap draft model guesses *k* tokens, the big model
  verifies them in one pass → fewer expensive forward passes when the draft is
  right. Latency win; wasted work when it's wrong.

## 🔬 Hands-on lab
1. Stand up a gateway (LiteLLM proxy / nginx / a small Flask like whisper_remote)
   on **neuron**; route `/v1/*` to the GB10 backend. Add a key + rate limit.
2. Metrics: scrape vLLM's Prometheus endpoint → a Grafana (or simple) dashboard.
   📹 FILM: TTFT and tok/s gauges moving under load.
3. Enable speculative decoding with a small draft model; A/B latency.
   📹 FILM: the latency drop + the "acceptance rate" number.
4. Resilience: launchd/systemd auto-restart + health check; then **integrate with
   NUT** so an on-battery event drains in-flight requests and shuts the model
   down cleanly before the UPS dies (extend your existing 120s flicker-safe
   timer). 📹 FILM: pull the plug, watch graceful drain.

## 💥 Gotchas
- No auth on a self-hosted LLM on your LAN = anyone on the network burns your
  GPU. Gate it even at home.
- Speculative decoding *hurts* if the draft model is a poor match (low acceptance
  → wasted verification). Measure acceptance rate, don't assume.
- Ungraceful shutdown mid-generation can corrupt KV state / leave GPU memory
  wedged — the UPS integration isn't optional for an always-on box.

## 🔁 Recap + one-liner
- Gateway = one stable URL; observability = TTFT + tok/s live; spec-decoding =
  latency for complexity; UPS-aware shutdown = it survives your power.
- This is the difference between "I ran a model once" and "I operate an inference
  service."

> **Sovereignty isn't running the model — it's running it so reliably that your
> other software forgets the cloud ever existed.**

## ❓ Audience quiz
1. Why route every app through a gateway instead of pointing them at the vLLM
   port directly?
2. Which two metrics separately tell you prefill health vs decode health, and why?
3. When does speculative decoding make things *worse*?

<details><summary>Answers</summary>

1. Decoupling: swap/upgrade/scale backends, add auth + rate limits + logging, all
   without touching clients. 2. **TTFT** = prefill health (compute/queue); **tok/
   s** = decode health (bandwidth/batch) — Module 00's two regimes as two gauges.
   3. When draft acceptance is low: you pay draft + verification but reject the
   guesses → net extra work.
</details>
