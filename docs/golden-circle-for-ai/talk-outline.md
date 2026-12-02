# The Golden Circle for AI, by Eri Santos: Talk Outline (30 min)

> **Run of show:** 25 min content + 5 min Q&A (16 slides). Optional +15 min extension at the end.
> **Companion article:** [README.md](README.md) · **Exercises:** [exercises.md](exercises.md)
>
> **Format convention (Google Slides-ready):** slides are separated by `---`. Each slide has a `#` title (slide title), at most 4 bullets (slide body), a `Visual:` line (what to place on the slide), and a `> **Speaker notes:**` block (paste into the speaker notes).

| # | Segment | Min | Slides | Article § |
| :---: | :--- | :---: | :---: | :---: |
| 1 | Hook | 3 | 1–2 | 1 |
| 2 | Golden Circle → Golden Circle for AI | 3 | 3–4 | 2–3 |
| 3 | Agents fill the gap + evidence | 4 | 5–6 | 3–5 |
| 4 | Prompt vs. context vs. harness | 2 | 7 | 6 |
| 5 | Two-layer WHY | 5 | 8–10 | 7 |
| 6 | Where the WHY lives | 4 | 11–12 | 8–9, 10.5 |
| 7 | Example: PoC → production | 2 | 13 | 10.2 |
| 8 | Anti-patterns + call to action | 2 | 14–15 | 11–12 |
| 9 | Q&A | 5 | 16 | — |
| | **Total** | **30** | **16** | |

---

# The Golden Circle for AI

- Why your AI agents need to know *why*
- Eri Santos

Visual: assets/golden-circle-for-ai.png (full-bleed title slide)

> **Speaker notes:** (0:00–0:30) Welcome. "Quick show of hands: who has had an agent build something technically great that was completely wrong for what you actually needed?" Let hands go up. "Today I'll explain why that happens, and the 15 lines of Markdown that fix most of it."

---

# One prompt, three realities

- "Build me an e-commerce website with a catalog, cart, and checkout."
- 🚀 Launching a company · 📊 BigQuery demo for a customer · 🎓 Teaching databases
- Same WHAT, completely different right answers

Visual: The three-column table from article §1 (auth, data, suggestions, over-engineering risk, lifespan)

> **Speaker notes:** (0:30–3:00) Read the prompt aloud. **Audience question:** "Without any more info, what will your agent assume?" (Take 2–3 answers. Usually: production-grade, secure, scalable.) Reveal the table row by row. Land on the demo column: "Every one of these is a decision the prompt never mentioned. The agent will make all of them anyway. For an engineer with a customer demo on Thursday, an hour of security hardening on synthetic data is pure waste. The agent did nothing wrong. It just didn't know *why*." Transition: "There's a framework for this, and it's 15 years old."

---

# The Golden Circle (Simon Sinek)

- WHAT: everyone knows it · HOW: some know it · WHY: very few
- Great leaders communicate inside-out: WHY → HOW → WHAT
- "People don't buy what you do; they buy why you do it."

Visual: Classic three-ring Golden Circle (WHY / HOW / WHAT), cite TEDx 2009 + *Start With Why*

> **Speaker notes:** (3:00–4:30) Quick refresher. Most of the room has seen it. Apple example in one breath: "We believe in challenging the status quo… we just happen to make great computers." Mention the brain mapping briefly: the WHY speaks to the part of the brain that drives decisions but has no language. "Hold on to that idea, decisions without words, because that's exactly what agents do in the gaps of our prompts." Caveat: neuroscientists see it as a simplification; we use it as an analogy.

---

# The Golden Circle for AI

- WHAT: the task (always told)
- HOW: stack, conventions, constraints (sometimes told)
- WHY: purpose + stakes & end state (**rarely told**)

Visual: assets/golden-circle-for-ai.png

> **Speaker notes:** (4:30–6:00) "Map it onto how we work with agents. Our prompts are almost all WHAT. Our AGENTS.md files and specs add HOW. Almost nobody writes down WHY." Point to the center: "In Sinek's model, the WHY drives decisions the WHAT never spells out. In agents, the WHY drives the judgment calls the prompt never spells out."

---

# Agents always fill the gap, and they act on it

- Every prompt is underspecified, by necessity
- Agents fill gaps with **actions**: files, dependencies, infrastructure
- No WHY → they optimize for the *average* requester, not you
- The result is miscalibration in **both** directions

Visual: Symptom table from article §3 (over-built demo ↔ under-protected regulated system)

> **Speaker notes:** (6:00–8:00) Stress that gap-filling is the *value* of agents. We want them to infer and suggest. "When an agent fills a gap it's answering 'what would this person most likely want?'. Without a WHY, it answers for the average of everyone who ever asked for something similar." Then the key nuance: it isn't only over-engineering. The same missing WHY makes an agent under-protect a regulated workload. "Only the WHY tells it which way to lean."

---

# The evidence: reasons generalize

- Anthropic: "explain why such behavior is important… Claude can generalize from the explanation"
- `NEVER use ellipses` → `…read aloud by a TTS engine, so never use ellipses`
- Commander's Intent: **purpose + end state** → disciplined initiative
- Kiro `product.md`: "the 'why' behind technical decisions"

Visual: Before/after ellipses prompt on the left; "Commander's Intent = Purpose + End State" on the right

> **Speaker notes:** (8:00–10:00) Ellipses example: the rule bans one character; the reason teaches the goal (speakable output), so the model also avoids emoji and tables. "You get rules you never wrote." Military: orders run out when the plan breaks; intent keeps working. "The prompt is the order. The WHY is the intent that keeps working after the prompt runs out." Tools are converging: Kiro literally documents product.md as "the why behind technical decisions."

---

# Prompt, context, or harness engineering?

- Prompt engineering: the WHY lives in one turn and evaporates
- Context engineering: the WHY must be in the window at **every step**
- Harness engineering: make it automatic and durable (AGENTS.md)
- **Verdict: context engineering, delivered through the harness**

Visual: Three-row table from article §6 with the verdict highlighted

> **Speaker notes:** (10:00–12:00) Keep the definitions brief. Cite Anthropic ("smallest set of high-signal tokens") and Karpathy ("just the right information for the next step"). The WHY is the definition of high-signal, low-token context. In Thoughtworks' harness model (guides, sensors, human gates), the WHY is the most fundamental *guide*: it steers before the agent acts. "If you only say it in chat, you'll forget tomorrow, and your teammate's agent never sees it."

---

# A strong WHY has two layers

- **Purpose:** what, for whom, so that what outcome; context (demo, PoC, prod…)
- **Stakes & End State:** compliance, scale, lifespan, data, trade-offs, non-goals
- Borrowed from doctrine: purpose + end state

Visual: Two stacked boxes: "Purpose" over "Stakes & End State"

> **Speaker notes:** (12:00–13:30) "'This is for a startup' is better than nothing, but it leaves most judgment unanchored." Walk through layer 2: "PCI DSS, GDPR, 2,000 concurrent users, a two-week lifespan, synthetic data. Each one changes hundreds of small decisions: logging, caching, test depth, which suggestions are worth making." Trade-off priorities are the tie-breaker for every judgment call.

---

# Every constraint carries its *because*

- ❌ `Must be PCI DSS compliant.`
- ✅ `We accept card payments directly, so we must pass PCI DSS.`
- The *because* lets the agent find risks you never listed
- Same mechanism as the ellipses example

Visual: Naked-vs-because table from article §7 (PCI, 2,000 users, demo hardening)

> **Speaker notes:** (13:30–15:00) Walk the PCI row: with the because, the agent flags a debug log printing request bodies, a test fixture with a realistic card number, an analytics event capturing form fields. None of those were in your instructions. 2,000-users row: "because of a TV spot" means *burst* traffic, so cold starts and pre-warming matter, not just steady state. Demo row: the because makes it add a NOT FOR PRODUCTION banner on its own.

---

# Stakes go in the WHY; controls go in the HOW

- WHY: "Card payments, so PCI DSS" · HOW: "hosted payment page, tokenization"
- WHY changes slower than HOW
- The WHY lets the agent *derive* HOW you didn't write
- Keeps AGENTS.md short

Visual: WHY → HOW derivation table from article §7

> **Speaker notes:** (15:00–17:00) "You might swap payment providers three times; the PCI obligation never moves." If you only write the HOW, the agent can't reason about the obligation behind it, and it can't push back when a change would violate it. Disclaimer: naming a framework makes the agent aware; it doesn't make you compliant.

---

# Where the WHY lives

- **Project:** root `AGENTS.md`, `## Why` at the top
- **Area:** nested `AGENTS.md` · **Feature:** spec `## Why` · **Task:** one sentence
- Bridge every tool: `context.fileName`, `@AGENTS.md`, symlink
- Agents you **ship**: ADK `static_instruction` / `GlobalInstructionPlugin`

Visual: Layered model table from article §8 + a small bridge table

> **Speaker notes:** (17:00–19:00) Why AGENTS.md: auto-loaded, vendor-neutral (Codex, Jules, Cursor, Amp, Factory; Linux Foundation stewardship), version-controlled, reviewed in PRs. Closest file wins, so nested files scope area WHYs. Key point: the Golden Circle applies twice, to the coding agent building your demo *and* to the agent you deliver to the customer. In ADK, a stable product WHY is perfect for `static_instruction` (cache-friendly), or `GlobalInstructionPlugin` across a multi-agent tree (`global_instruction` is deprecated).

---

# Keep it short: ≤ ~15 lines, or Summary + Link

- 2026 research: generic context files add ~20% cost; overviews don't help; instructions **are** followed
- Import (`@WHY.md`) = full tokens every turn · Link = read on demand
- Summary inline + link **with a trigger**: "read before planning a feature"

Visual: The AGENTS.md `## Why` template (left) + Import vs. Link table (right)

> **Speaker notes:** (19:00–21:00) Be honest about the research. Gloaguen et al. found that context files often don't improve benchmark success and cost 20%+ more, but instructions are well followed and overviews aren't helpful. Lulla et al. found 28.64% lower median runtime. 42% of popular repos show context bloat. Interpretation: benchmarks are well-specified tasks where the WHY matters least. The WHY earns its keep on open-ended work like demos, prototypes, and architecture. So write it short, decision-oriented, and instructional. When it grows, keep the decision-critical summary inline and link the rest with a read trigger.

---

# A classic: the PoC that became production

- Week 1 WHY: "1-week PoC, synthetic data, win the evaluation"
- Month 3: customer signs, "just promote the PoC"
- Stale WHY → agent keeps optimizing for a demo on real data
- **The WHY changes first.** One commit, and the agent proposes the migration

Visual: Before/after WHY snippets from article §10.2 (PoC → GDPR, 99.9% freshness SLA, real PII)

> **Speaker notes:** (21:00–23:00) Most people who build demos have lived this. Show the one-commit WHY update: GDPR, freshness SLA, multi-year, real PII, correctness > compliance > cost. Illustrative behavior after the update: dead-letter queues, EU residency, policy tags for PII, retention, freshness alerting, and a plan to remove the PoC shortcuts. "It now recognizes its own earlier code as non-compliant, because it knows the new WHY."

---

# Anti-patterns

- Vague WHY · WHY bloat · Stale WHY · WHY vs. HOW conflict
- Naked constraints · **Demo leakage** · WHY only in chat
- The codebase tour posing as a WHY

Visual: Anti-pattern table from article §11

> **Speaker notes:** (23:00–24:00) Spend the time on two of them. *Demo leakage*: "hardening is a non-goal" code quietly becomes the base of production. Fix: state lifespan and "never deploy with real data" in the WHY, plus visible markers. *WHY only in chat*: it's gone next session and invisible to your teammates' agents.

---

# Your call to action

- Add a `## Why` to the top of one repo's `AGENTS.md` **today**
- Two layers · every constraint has a because · ≤ ~15 lines
- Update it at every milestone: demo → pilot → production
- **Start with WHY. Write it down. Put it where every agent will read it.**

Visual: The Golden Circle for AI canvas (article §12) + link to templates/AGENTS.why-template.md

> **Speaker notes:** (24:00–25:00) Close with the Sinek callback: "People don't buy what you do; they buy why you do it. Agents don't buy anything, but they *decide* constantly, in every gap we leave. Give them the WHAT and they'll do the task. Give them the WHY and they'll make the hundred decisions you never wrote down the way you would have, and tell you what you forgot to ask for." Share the repo link for the template.

---

# Q&A

- Template: `articles/01-golden-circle-for-ai/templates/`
- Article: `articles/01-golden-circle-for-ai/README.md`

Visual: assets/golden-circle-for-ai.png + repo link / QR code

> **Speaker notes:** (25:00–30:00) Likely questions and short answers:
> - *"Doesn't the research say AGENTS.md doesn't help?"* It says generic files and overviews don't help benchmark success, and that instructions are followed. A short, decision-oriented WHY is the opposite of an overview, and it targets open-ended work that benchmarks don't measure.
> - *"Why not a separate WHY.md?"* Great once it passes about 15 lines: keep a summary inline plus a link with a trigger. Importing it costs full tokens every turn.
> - *"Our tool reads CLAUDE.md / GEMINI.md."* Bridge with `@AGENTS.md`, `context.fileName`, or a symlink. Keep one source of truth.
> - *"What about agents I build?"* Product WHY goes in the system instruction: ADK `static_instruction` or `GlobalInstructionPlugin`.

---

## Optional +15 min extension

| Min | Activity | Source |
| :---: | :--- | :--- |
| 8 | **Live exercise:** attendees rewrite a WHY-less prompt for a current customer engagement into a two-layer WHY, then pair-share ("What would your agent do differently now?") | [exercises.md, Exercise 3](exercises.md#exercise-3-write-a-two-layer-why-for-your-current-engagement) |
| 5 | **Extra example:** executive demo agent vs. regulated credit-decision assistant + ADK code walkthrough | Article §10.3, §10.5 |
| 2 | Wrap-up | — |
