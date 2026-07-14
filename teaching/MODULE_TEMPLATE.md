# Module template

Copy this to `modules/NN-slug.md` when starting a new episode.

```markdown
# Module NN — <Title>

- **Runtime:** ~XX min video / ~YY min read
- **Difficulty:** ●○○ / ●●○ / ●●●
- **Prereqs:** modules …
- **Hardware:** …
- **You ship:** <the concrete artifact by the end>

## 🎬 Cold open (the hook)
> One or two sentences. State the tension or the surprising claim. This is the
> thumbnail-and-first-15-seconds. Example: "This model is 200 GB. My GPU has
> 128. Here's how it runs anyway."

## 🎯 Learning objectives
After this, the viewer can:
- …

## 🧠 Mental model
The core concept in plain language. One analogy. One diagram to draw on screen
(describe it in ASCII here so you can reproduce it live).

## 🔬 Hands-on lab
Numbered steps. Every command copy-pasteable. Show **expected output**.
Mark `📹 FILM:` where the visual payoff is (a benchmark number, a graph, a
model loading across GPUs).

## 💥 Gotchas
The things that break. This is retention gold — narrate the failure, then the fix.

## 🔁 Recap + one-liner
Three bullets. Then the tweetable takeaway in **bold**.

## ❓ Audience quiz
Three questions (with answers hidden below a `<details>` for the blog).
```

## Style notes for teaching this topic

- **Always run the code on screen.** Inference is visceral — tokens/sec, a
  progress bar, memory filling up. Don't narrate over slides when you could show
  a terminal.
- **Lead with the bottleneck.** Every module has one thing that dominates
  (memory, bandwidth, batching). Name it early; it's the spine of the episode.
- **Numbers, not adjectives.** "3.2× faster" beats "much faster." Benchmark
  everything; put the number in the title when it's spicy.
- **Show the failure first.** OOM, then the fix. The struggle is the content.
