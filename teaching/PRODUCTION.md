# Production playbook — turning modules into videos + posts

Each module is written to become **both** a YouTube episode and a blog post from
one source. Here's the workflow.

## The episode arc (reuse every time)

1. **Cold open (0:00–0:20)** — the module's 🎬 hook, spoken over the *end result*
   (the benchmark, the model loading, the chat working). Show the payoff first.
2. **Stakes (0:20–1:00)** — why this matters / the sovereignty thread. One line.
3. **Mental model (2–5 min)** — whiteboard/animate the 🧠 section. One diagram,
   one analogy. Don't over-teach; the lab reinforces it.
4. **Lab (bulk of the episode)** — screen-record the 🔬 steps live. Hit every
   `📹 FILM` beat. **Show failures**, then fixes.
5. **Recap (last 1–2 min)** — the three bullets + the bold one-liner as the
   outro card.
6. **Quiz** — pin question #1 as a comment; answer in the next episode's intro.

## Screen-recording the labs

- Terminal at large font; light-on-dark or dark theme, high contrast.
- Keep a **second pane with `watch nvidia-smi`** during any serving lab — memory
  moving on screen is the best visual this topic has.
- Pre-pull models/weights **before** recording (downloads are dead air); cut to
  the loaded state.
- Save real terminal output into `labs/<module>/expected_output.txt` so the blog
  version has copy-pasteable results.

## Titles & thumbnails (numbers sell)

- Put the spicy number in the title: *"Running a 357B Model at Home (2× GB10)"*,
  *"64 Users, 1 GPU — How Batching Works"*.
- Thumbnail: the `nvidia-smi` memory bar or the tokens/sec graph + one big number.
- Avoid vague titles ("Intro to Inference"). Lead with the concrete feat.

## Blog version (same source)

- The module `.md` is ~80% of the post already. Expand the 🧠 section with the
  diagrams as images; embed the `📹 FILM` moments as GIFs/screenshots.
- Put the quiz `<details>` blocks in verbatim — they render as spoilers.
- Cross-link modules as a series; the README table is your series index.

## Season framing (the throughline)

Open episode 00 and close episode 06 on the **same thesis**: *owning the
inference stack is a durable skill/edge.* Every module is a rung: fits-on-one-box
→ split-across-GPUs → split-across-machines → host-the-real-thing → cluster-the-
big-one → operate-it-for-real. State the rung explicitly at each episode's start
so the arc is legible.

## Suggested cadence

One module every 1–2 weeks → a ~7-episode season over a quarter. Build the lab,
*then* record — never debug on camera unless the debugging IS the lesson (it
often is).
