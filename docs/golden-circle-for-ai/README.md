# The Golden Circle for AI, by Eri Santos

### Why your AI agents need to know *why* you're building, and where to write it down so they never forget

![The Golden Circle for AI, by Eri Santos: WHY (Purpose + Stakes & End State) at the center, HOW (Stack, Conventions, Constraints) in the middle ring, WHAT (the task or feature) in the outer ring](assets/golden-circle-for-ai.png)

> **TL;DR.** We tell AI agents **WHAT** to build all the time. Sometimes we tell them **HOW**. We almost never tell them **WHY**. But agents *always* fill gaps in our instructions, and then they *act* on those assumptions. The **WHY** decides whether that gap-filling helps you or hurts you. Treat the WHY as a first-class engineering artifact. It's **context engineering, delivered through the harness**: write it once, in two layers (**Purpose** + **Stakes & End State**), at the top of your `AGENTS.md`, so it's present in every interaction.

**Reading time:** ~25 minutes.
**Companion materials:** [30-minute talk outline](talk-outline.md) · [Exercises](exercises.md) · [`AGENTS.md` WHY template](templates/AGENTS.why-template.md) · [Full `WHY.md` template](templates/WHY.template.md)

---

## Table of Contents

0. [Learning Objectives](#0-learning-objectives)
1. [One Prompt, Three Realities](#1-one-prompt-three-realities)
2. [The Golden Circle in 90 Seconds](#2-the-golden-circle-in-90-seconds)
3. [Agents Always Fill the Gap](#3-agents-always-fill-the-gap)
4. [The Evidence That WHY Works](#4-the-evidence-that-why-works)
5. [Treat Your Agent Like a Teammate](#5-treat-your-agent-like-a-teammate)
6. [Prompt, Context, or Harness Engineering?](#6-prompt-context-or-harness-engineering)
7. [The Two Layers of a Strong WHY](#7-the-two-layers-of-a-strong-why)
8. [Where Your WHY Should Live](#8-where-your-why-should-live)
9. [The Template, and What to Do When Your WHY Outgrows It](#9-the-template-and-what-to-do-when-your-why-outgrows-it)
10. [Worked Examples](#10-worked-examples)
11. [Anti-Patterns](#11-anti-patterns)
12. [The Golden Circle for AI Canvas](#12-the-golden-circle-for-ai-canvas)
13. [References](#13-references)

---

## 0. Learning Objectives

By the end of this article you will be able to:

1. **Explain** Simon Sinek's Golden Circle and how it maps onto the way we instruct AI agents.
2. **Explain** why agents *must* fill gaps, and why the WHY is what calibrates that gap-filling.
3. **Write** a two-layer WHY (**Purpose** + **Stakes & End State**) in which every constraint carries its *because*.
4. **Choose** where a given WHY belongs: a prompt, a spec, a nested `AGENTS.md`, the root `AGENTS.md`, or a system instruction for an agent you ship.
5. **Avoid** the most common WHY anti-patterns: vague WHYs, WHY bloat, stale WHYs, naked constraints, and "demo leakage".

---

## 1. One Prompt, Three Realities

Picture three engineers who each open a coding agent and type exactly the same thing:

> *"Build me an e-commerce website with a product catalog, cart, and checkout."*

Same **WHAT**. Now look at what each of them *actually* needs:

| Judgment call the agent will make anyway | 🚀 **WHY: "I'm launching a new company"** | 📊 **WHY: "It's a demo for a customer to showcase BigQuery analytics"** | 🎓 **WHY: "It's a workshop to teach database design"** |
| :--- | :--- | :--- | :--- |
| **Auth & security** | Real auth, PCI-scoped payments, hardening | Stub auth, fake checkout. **Don't spend an hour on hardening** | Simple auth, explained in comments |
| **Data** | Real catalog, migrations, backups | **Rich synthetic clickstream + orders streaming into BigQuery** | A clean, normalized schema with visible SQL |
| **What a *good* suggestion looks like** | "Add SEO, abandoned-cart emails, a payment provider" | "Add a live revenue dashboard and a churn-risk panel the customer's CDO will love" | "Add an exercise: write the top-N products query" |
| **Risk of over-engineering** | Low | **Very high** | Medium |
| **Expected lifespan** | Years | Two weeks | One semester |

Every row is a decision **the prompt never mentioned**, and the agent will make all of them anyway. Without a WHY, a well-meaning agent typically optimizes for the most "responsible" generic interpretation: production-grade security, scalable architecture, and comprehensive tests. That's exactly right for the founder. It's hours of wasted effort for the engineer whose customer demo is on Thursday, and it's a confusing wall of abstractions for the workshop students.

**The agent didn't do anything wrong. It just didn't know *why*.**

---

## 2. The Golden Circle in 90 Seconds

In his 2009 TEDx talk *How Great Leaders Inspire Action* and his book *Start With Why*, Simon Sinek describes three concentric circles [[1]](#ref1) [[2]](#ref2):

- **WHAT** (outer circle): what an organization does: its products and services. *Every* organization knows its WHAT.
- **HOW** (middle circle): how it does it: its process, its differentiators. *Some* organizations know their HOW.
- **WHY** (center): its purpose, cause, or belief. *Very few* organizations can articulate it. And no, "to make money" is a result, not a WHY.

Most organizations communicate **outside-in**: *"We make great computers. They're beautifully designed and easy to use. Want to buy one?"* Inspiring organizations communicate **inside-out**. Sinek's famous Apple example: *"Everything we do, we believe in challenging the status quo. We believe in thinking differently. The way we challenge the status quo is by making our products beautifully designed, simple to use, and user-friendly. We just happen to make great computers. Want to buy one?"*

His punchline: **"People don't buy what you do; they buy why you do it."** [[1]](#ref1)

Sinek also maps the circles onto the brain. The WHAT speaks to the neocortex (rational, analytical, language). The WHY and HOW speak to the limbic brain, which drives feelings, trust, and **decision-making** but has no capacity for language. That's why we often "can't explain" a gut decision.

> [!NOTE]
> Neuroscientists consider the limbic mapping a simplification. Here we use it strictly as **Sinek's analogy**, not as a neuroscience claim. It turns out to be a *very* useful analogy for AI agents, as you're about to see.

---

## 3. Agents Always Fill the Gap

Here's the analogy that makes the Golden Circle relevant to AI engineering:

> **In Sinek's model, the WHY drives *decisions* that the WHAT never spells out. In an AI agent, the WHY drives *judgment calls* that the prompt never spells out.**

### Every prompt is underspecified

No prompt, spec, or ticket can enumerate every decision. A "simple" feature request hides dozens of implicit choices: libraries, error handling, logging verbosity, test depth, data realism, naming, UX polish, security posture, performance budget, and whether to ask or just proceed.

### Modern agents don't just fill gaps; they *act* on them

Older chat models filled gaps with *text*. Today's agents fill gaps with **actions**: they create files, add dependencies, scaffold infrastructure, write migrations, and refactor neighboring code. Gap-filling isn't a bug. It's literally what makes agents useful: you want a collaborator that infers sensible defaults and proactively suggests improvements.

But an inference is only as good as the information it's based on. When an agent fills a gap, it's answering an unspoken question: *"What would the person asking for this most likely want?"* Without a WHY, the agent answers that question using the **average of everyone who has ever asked for something similar**. With a WHY, it answers it for **you**.

### What a missing WHY costs you

| Symptom | What happened |
| :--- | :--- |
| The agent builds production-grade infrastructure for a two-week demo | It assumed "real product" because that's the most common reason to build an e-commerce site |
| The agent "helpfully" adds features nobody asked for | Its suggestions were tuned for a generic user, not your goal |
| The agent asks the wrong clarifying questions (or none) | It doesn't know which ambiguities matter for your outcome |
| The agent applies strict security policies that block your demo flow | It can't distinguish "synthetic demo data" from "real customer PII" |
| The agent cuts corners on something that actually matters | It didn't know you're subject to a regulation or an SLA |

Notice that the last two rows cut in **opposite directions**. A missing WHY doesn't just cause over-engineering; it causes **miscalibration** in both directions. Only the WHY tells the agent which way to lean.

---

## 4. The Evidence That WHY Works

This isn't just intuition. Three very different sources converge on the same principle.

### 4.1 Model providers explicitly recommend explaining *why*

Anthropic's official prompting best practices include a section titled **"Add context to improve performance"**: *"Providing context or motivation behind your instructions, such as explaining to Claude why such behavior is important, can give Claude more information about your goals and help it deliver more targeted responses."* [[5]](#ref5)

Their example is perfect for this article:

| Less effective | More effective |
| :--- | :--- |
| `NEVER use ellipses` | `Your response will be read aloud by a text-to-speech engine, so never use ellipses since the text-to-speech engine will not know how to pronounce them.` |

And then the key sentence: **"Claude can generalize from the explanation."** [[5]](#ref5)

That's the whole thesis in miniature. The rule without a WHY bans one character. The rule *with* a WHY teaches the model the real goal (output must be speakable), so it also avoids emoji, ASCII tables, and anything else a TTS engine would mangle. **You get rules you never wrote.**

Google's prompting guidance makes the same point from a different angle: alongside *Persona*, *Task*, and *Format*, **Context** is one of the four core ingredients of an effective prompt [[19]](#ref19) [[20]](#ref20).

### 4.2 The military solved this problem a long time ago: Commander's Intent

Armies have faced "the plan never survives contact" for centuries. Their answer is **Commander's Intent**. U.S. Army doctrine (FM 3-0) describes it as a statement that *"includes the operation's purpose and the conditions that define the end state."* British doctrine describes intent as *"what the commander wants to achieve and **why**"* and notes that *"the best intents are clear to subordinates with minimal amplifying detail."* [[17]](#ref17) [[18]](#ref18)

The point of intent is **disciplined initiative**: when the situation changes and the orders no longer fit, subordinates can still make decisions that serve the mission, because they know *why* the mission exists and *what success looks like*.

Swap "subordinate" for "agent" and "orders" for "prompt", and you have the exact problem we face with AI agents. The prompt is the order. It will run out. **The WHY is the intent that keeps working after the prompt runs out.** We'll borrow both halves of doctrine, *purpose* and *end state*, in [Section 7](#7-the-two-layers-of-a-strong-why).

### 4.3 The tools are converging on persistent "intent" files

Spec-driven development tools are building the WHY right into their workflow. Kiro's steering documentation describes its `product.md` file as defining *"your product's purpose, target users, key features, and business objectives. This helps Kiro understand the 'why' behind technical decisions and suggest solutions aligned with your product goals."* [[13]](#ref13)

When a tool vendor literally writes *"the 'why' behind technical decisions"* into the spec of a file format, the industry is telling us something.

---

## 5. Treat Your Agent Like a Teammate

Think about how you'd hand work to a capable new colleague. You wouldn't say *"build an e-commerce site"* and walk away. You'd say *"We're showing BigQuery to a retail customer on Thursday. Their CDO cares about real-time revenue visibility. It just has to look great for a 15-minute demo, and it's all synthetic data, so don't worry about hardening."*

That one paragraph is enough for a good engineer to make a hundred good decisions without asking you a single question, and to proactively suggest the *right* extras.

The AGENTS.md specification itself uses this framing. Its guidance on what belongs in the file ends with: *"anything you'd tell a new teammate belongs here too."* [[3]](#ref3) Anthropic's context-engineering guidance asks for instructions at *"the right altitude"*: specific enough to guide behavior, but not hard-coded, brittle logic [[4]](#ref4). The WHY is the highest-altitude, highest-leverage information you can give.

> **If you'd tell a human colleague why, tell your agent why.**

---

## 6. Prompt, Context, or Harness Engineering?

So which discipline does "telling the agent WHY" belong to? Here's a quick refresher on the three terms, then the verdict.

| Discipline | Core question | Unit of work |
| :--- | :--- | :--- |
| **Prompt engineering** | *How do I word this request?* | A single prompt or turn |
| **Context engineering** | *What information must be in the model's context window at each step?* Anthropic: *"the smallest possible set of high-signal tokens that maximize the likelihood of some desired outcome."* [[4]](#ref4) Karpathy: *"the delicate art and science of filling the context window with just the right information for the next step."* [[6]](#ref6) | Everything in the context window: instructions, history, tools, retrieved docs, memory |
| **Harness engineering** | *What system around the model makes it reliable?* (Agent = Model + Harness [[8]](#ref8)) Thoughtworks breaks a harness into **guides** (pre-action steering), **sensors** (post-action verification), and **selective human gates** [[7]](#ref7) | Context files, rules, tools, tests, hooks, gates |

### The verdict

> **The WHY is a *context-engineering* concern, delivered through the *harness*.**

- If you type the WHY into a prompt, that's **prompt engineering**, and it evaporates at the end of the session. You'll forget to repeat it tomorrow, and your teammate's agent will never see it.
- Deciding that the WHY must be present for **every step of every task** is a **context-engineering** decision. It's high-signal, low-token information: exactly what Anthropic's definition asks for.
- Making that happen **automatically and durably** (in a version-controlled file every agent loads) is **harness engineering**. In Thoughtworks' terms, the WHY is the most fundamental **guide**: it steers behavior *before* the agent acts.

---

## 7. The Two Layers of a Strong WHY

A one-liner like *"this is for a startup"* is better than nothing, but it leaves a lot of judgment unanchored. Borrowing from Commander's Intent (purpose + end state), a strong WHY has **two layers**.

### Layer 1: Purpose (why this exists, and for whom)

- **What** you're building, **for whom**, and **so that** what outcome happens.
- **Context:** startup launch, customer demo, PoC, workshop, internal tool, production migration?

### Layer 2: Stakes & End State (what must be true when we're done, and why)

This is where the details that change *hundreds* of decisions live:

- **Compliance & regulatory obligations:** *"We take card payments, so we must pass PCI DSS."* *"We serve EU residents, so GDPR applies."*
- **Scale & performance targets:** *"2,000 concurrent users at launch, because of a marketing event."* *"p95 latency < 300 ms."*
- **Lifespan & data sensitivity:** *"2-week demo, synthetic data only"* vs. *"multi-year system with real PII."*
- **Trade-off priorities:** the tie-breaker for every judgment call, e.g. `security > correctness > speed > polish`, or for a demo, `wow-factor > speed > polish`.
- **Non-goals:** what *not* to spend effort on, and why.
- **When in doubt:** the default behavior when the agent is unsure (ask, prefer X, optimize for Y).

### Rule: every constraint carries its *because*

Remember the ellipses example: *a rule without a reason gets followed literally; a rule with a reason generalizes.* The same holds for stakes:

| ❌ Naked constraint | ✅ Constraint with its *because* | What the *because* unlocks |
| :--- | :--- | :--- |
| `Must be PCI DSS compliant.` | `We accept card payments directly, so we must pass PCI DSS.` | The agent can spot *new* card-data risks you never listed: a debug log that prints request bodies, a test fixture with a realistic card number, an analytics event capturing form fields |
| `Support 2,000 concurrent users.` | `Launch day is a national TV spot, so we expect a spike to 2,000 concurrent users within minutes.` | It reasons about **burst** traffic: cold starts, connection pools, pre-warming, CDN for the catalog, not just steady-state capacity |
| `No security hardening.` | `This is a 2-week customer demo on synthetic data, so security hardening is a non-goal. It must never be deployed with real data.` | It skips hardening *and* adds a `NOT FOR PRODUCTION` banner, avoids real-looking PII, and flags if you ever wire in a real data source |

### Separate the *stake* (WHY) from the *implementation* (HOW)

Compliance frameworks and scale targets absolutely belong in the WHY. But the specific *controls* you choose to meet them belong in the HOW:

| Belongs in the **WHY** (stakes & end state) | Belongs in the **HOW** (derived from the WHY) |
| :--- | :--- |
| "We take card payments, **so** we must pass **PCI DSS**." | "Use a hosted payment page with tokenization; never store or log a full card number (PAN)." |
| "We serve EU residents, **so** **GDPR** applies." | "Keep data in `europe-west` regions; implement data-subject deletion; pseudonymize analytics events." |
| "Expect **2,000 concurrent users** at launch, **because** of a TV campaign." | "Autoscale Cloud Run with min instances; CDN for static catalog; load-test at 2× peak." |
| "2-week demo; **security hardening is a non-goal**, **because** it's synthetic data only." | "Stub auth; seeded fake users; `NOT FOR PRODUCTION` banner." |

Why keep them separate?

1. **The WHY changes slower than the HOW.** You might swap payment providers three times; the PCI obligation never moves. A stable WHY keeps your `AGENTS.md` stable.
2. **The WHY lets the agent *derive* HOW you didn't write.** If you only write the HOW ("use tokenization"), the agent can't reason about the obligation behind it. If you write the WHY, it can propose controls you didn't think of, and push back when a change would violate the obligation.
3. **It prevents WHY bloat.** Each stake is one line. Detailed controls live in specs, rules files, or linked docs.

> [!IMPORTANT]
> Compliance frameworks appear in this article as **illustrative stakes**, not legal advice. Naming a framework in your WHY makes the agent *aware* of the obligation; it doesn't make the system compliant. Compliance still requires your security, legal, and audit processes.

---

## 8. Where Your WHY Should Live

### Every interaction needs it → root `AGENTS.md`

The WHY should be present in **every** interaction in a project. That rules out the prompt as its primary home. The best default is the **root `AGENTS.md`**, in a `## Why` section **at the very top**:

- **It's automatically loaded.** That's the whole point of the format. AGENTS.md describes itself as *"a README for agents: a dedicated, predictable place to provide the context and instructions to help AI coding agents work on your project."* [[3]](#ref3)
- **It's vendor-neutral.** It emerged from collaboration across OpenAI Codex, Amp, Jules from Google, Cursor, and Factory, is used by 60k+ open-source projects, and is now stewarded by the Agentic AI Foundation under the Linux Foundation [[3]](#ref3).
- **It's version-controlled.** The WHY is reviewed in PRs, shared with every teammate (human or agent), and its history is auditable.
- **It's at the top for a reason.** It's the lens for reading every other instruction in the file.

### The layered model

Not every WHY is project-wide. Scope it to where it applies:

| Layer | Scope | Home | Example |
| :--- | :--- | :--- | :--- |
| **Project WHY** | The whole repo, every interaction | Root `AGENTS.md` → `## Why` (top of file) | "New company; must pass PCI DSS; 2,000 concurrent users at launch" |
| **Area WHY** | A sub-project or folder | Nested `AGENTS.md` (*"the closest AGENTS.md to the edited file wins"* [[3]](#ref3)) | "This folder is workshop material: clarity beats cleverness" |
| **Feature WHY** | One feature or spec | A `## Why` / *Motivation* section in the spec file | "Ops needs this report to cut on-call triage time in half" |
| **Task WHY** | One turn | One sentence in the prompt | "…because the customer meeting is tomorrow at 9 a.m." |

Two rules of thumb:
- **Each layer narrows the one above it; it never contradicts it.** If a task WHY contradicts the project WHY, update the project WHY (or you're about to build the wrong thing).
- AGENTS.md notes that *"explicit user chat prompts override everything"* [[3]](#ref3). That's useful for one-off deviations, but don't let important WHYs live only in chat.

### Tool bridges: one WHY, every agent

Not every tool reads `AGENTS.md` by default. Keep **one source of truth** and bridge to it:

| Tool | Native file | Bridge to `AGENTS.md` |
| :--- | :--- | :--- |
| Codex, Jules, Cursor, Amp, Factory, and others | `AGENTS.md` | Native |
| **Gemini CLI** | `GEMINI.md` | Either set `context.fileName` in `.gemini/settings.json` (e.g. `["AGENTS.md", "GEMINI.md"]`), or put `@./AGENTS.md` in `GEMINI.md`. Gemini CLI supports `@file.md` imports [[16]](#ref16) |
| **Claude Code** | `CLAUDE.md` | `@AGENTS.md` import at the top of `CLAUDE.md`, or `ln -s AGENTS.md CLAUDE.md` |

`.gemini/settings.json`, which makes Gemini CLI load `AGENTS.md` natively:

```json
{
  "context": {
    "fileName": ["AGENTS.md", "GEMINI.md"]
  }
}
```

### Same idea, different file: what other tools call "the WHY"

You'll meet the WHY under other names. Here's what each of these is and which Golden Circle ring it maps to:

- **Kiro steering files (`product.md`, `tech.md`, `structure.md`).** [Kiro](https://kiro.dev/) is an agentic IDE built around spec-driven development. It keeps persistent "steering" files in `.kiro/steering/` that are loaded into its interactions. `product.md` holds the product's purpose, target users, key features, and business objectives. Kiro's docs say it exists so the agent understands *"the 'why' behind technical decisions."* [[13]](#ref13) `tech.md` (stack and technical constraints) and `structure.md` (codebase layout) are the HOW. **`product.md` ≈ WHY.**
- **GitHub Spec Kit `constitution.md`.** [Spec Kit](https://github.com/github/spec-kit) is GitHub's open-source toolkit for spec-driven development: you write a spec, generate a plan, break it into tasks, then implement. The **constitution** holds the project's non-negotiable principles ("articles"). The planning step enforces them through explicit gates, such as a *Simplicity Gate* and an *Anti-Abstraction Gate* [[14]](#ref14). The constitution is mostly **HOW-level principles**; the feature `spec.md` (user stories, the value to the user) is where the **feature-level WHY** lives. A good test: does each constitution article carry its *because*?
- **ADK system instructions, for agents *you build*.** Everything so far concerns the *coding agents that build for you*. But the Golden Circle applies just as much to the *agents you build and ship to customers*. In Google's Agent Development Kit (ADK), that's the agent's instruction. See [the ADK example in Section 10](#105-bonus-the-golden-circle-inside-agents-you-build-adk).

---

## 9. The Template, and What to Do When Your WHY Outgrows It

### 9.1 The `## Why` block for `AGENTS.md`

Copy this to the top of your `AGENTS.md` (also available as [`templates/AGENTS.why-template.md`](templates/AGENTS.why-template.md)):

```markdown
## Why (read this first)

### Purpose
- We are building: <what> for <audience> so that <outcome>.
- Context: <startup launch | customer demo | PoC | workshop | internal tool | production migration>.

### Stakes & End State
- Compliance/regulatory: <framework or law> because <reason>.
- Scale/performance: <target> because <reason>.
- Lifespan & data: <2 weeks | multi-year>; <synthetic | real PII | regulated data>.
- Trade-off priorities: <e.g. security > correctness > speed > polish>.
- Non-goals: <what NOT to spend effort on> because <reason>.
- When in doubt: <ask first | prefer X | optimize for Y>.
```

Aim for **≤ ~15 lines**. Every line should change a decision. If deleting a line wouldn't change anything the agent does, delete it.

### 9.2 Why short matters: what the 2026 research says

There's now real evidence on context files, and it's nuanced. It's worth knowing:

- **Generic context files often don't help, and they cost money.** *Evaluating AGENTS.md* (Gloaguen et al., 2026) found that context files *"do not generally improve task success rates, while increasing inference cost by over 20% on average."* Crucially, it also found that *"instructions in the context files are well followed by coding agents"*, while *"repository overviews … are not helpful."* [[9]](#ref9)
- **But they can make agents faster.** A study of 124 real pull requests found that `AGENTS.md` was associated with a **28.64% lower median runtime** and **16.58% fewer output tokens**, with comparable task completion [[10]](#ref10).
- **Context files can't fix skill gaps.** A two-agent ablation (Claude Code and Codex) found that context strategy didn't measurably move correctness on benchmark tasks; failures came from implementation skill, not missing repository knowledge [[11]](#ref11).
- **Bloat is widespread.** Across 100 popular repos, **42%** of `AGENTS.md`/`CLAUDE.md` files showed *Context Bloat*, and bloat frequently co-occurs with *Conflicting Instructions* [[12]](#ref12).

**How to read this as an engineer:** these studies measure *task success on well-specified benchmark issues*, where the WHAT is already precise and pass/fail is decided by tests. That's precisely the setting where the WHY matters *least*. The WHY earns its keep on **underspecified, open-ended work**: new features, prototypes, demos, and architecture. That's where agents make judgment calls and suggestions that no test measures. The research tells us *how* to write the WHY: **short, decision-oriented, and instructional** (agents follow instructions well), **not a codebase tour** (overviews don't help) and **not bloated** (bloat costs tokens and breeds conflicts).

### 9.3 When your WHY outgrows `AGENTS.md`: the *Summary + Link* pattern

Real projects accumulate more WHY than fits in 15 lines: personas, success metrics, compliance details, the history of key decisions. Should you split it into its own file? **Yes, but understand that there are two very different ways to "point to another file":**

| Mechanism | Example | What the agent actually receives | Token cost | Reliability |
| :--- | :--- | :--- | :--- | :--- |
| **Import** (inlined at load time) | `@./docs/WHY.md` inside `GEMINI.md` or `CLAUDE.md` | The **entire file**, in every interaction, automatically | Same as pasting it in. **No savings** | High, but tool-specific (not part of the `AGENTS.md` standard) |
| **Link** (read on demand) | `See [docs/WHY.md](docs/WHY.md)` | **Only the link text.** The agent opens the file *if it decides to* | Low (progressive disclosure) | Medium. The agent may never open it |

So splitting only helps if the **decision-critical part stays inline**. The pattern is to keep a short summary in `AGENTS.md` and link to the full document *with a trigger*:

```markdown
## Why (summary: read this first)
- Building: a BigQuery real-time analytics demo for a (fictional) retailer so their CDO
  sees live revenue and churn insights in a 15-minute meeting.
- Stakes: synthetic data only; 2-week lifespan; security hardening is a NON-GOAL
  (must never be deployed with real data).
- Trade-offs: wow-factor > speed > code polish.
- When in doubt: optimize for the live demo flow; ask before adding new infrastructure.
- Full WHY (personas, demo script, success metrics, history): [docs/WHY.md](docs/WHY.md).
  **Read it before planning a new feature or making an architectural decision.**
```

Rules of thumb:

1. **Split threshold.** Keep the WHY inline while it's ≤ ~15 lines. Beyond that, use *Summary + Link*.
2. **The summary must stand alone.** Purpose, top stakes, non-goals, trade-offs, and "when in doubt" stay inline, because the agent may never open the link.
3. **Give the link a trigger.** *"Read it before planning a feature"* turns a passive link into an instruction, and agents follow instructions well [[9]](#ref9). Thoughtworks calls this **progressive disclosure**: load detail when it's relevant, rather than stuffing every session [[7]](#ref7).
4. **Import only when the full WHY is worth its tokens on every single turn.** Do it deliberately, knowing you're paying for it.
5. **Single source of truth.** Update the summary and the full file in the same commit, so they never drift apart.
6. **Bonus for humans.** A standalone `WHY.md` doubles as a stakeholder-ready product brief, the same idea behind Kiro's `product.md`. A starter is in [`templates/WHY.template.md`](templates/WHY.template.md).

---

## 10. Worked Examples

> [!NOTE]
> **Illustrative examples.** The agent behaviors below represent typical coding-agent tendencies. They are not captured transcripts, and real runs vary by model and tool.

### 10.1 E-commerce: same WHAT, three WHYs

**Prompt (identical in all three cases):** *"Add user accounts and a checkout flow."*

| | 🚀 Startup | 📊 Customer analytics demo | 🎓 Database workshop |
| :--- | :--- | :--- | :--- |
| **WHY block (excerpt)** | `New company. We accept cards, so PCI DSS applies. 2,000 concurrent users at launch (TV campaign). security > correctness > speed.` | `2-week BigQuery demo for a retail CDO. Synthetic data only. Hardening is a non-goal. wow-factor > speed > polish.` | `Teaching normalized schema design to beginners. Clarity > cleverness. Every table must be explainable in one sentence.` |
| **Likely agent decisions** | Hosted payment page with tokenization, no card data in logs, rate limiting, auth with MFA option, load-test script | Fake checkout that emits realistic `order_completed` events to BigQuery; seeded personas; one-click demo reset | `users`, `orders`, `order_items`, `products` tables with comments; the checkout is a SQL transaction students can read |
| **Likely clarifying questions** | "Which payment provider? Do you need SCA for EU cards?" | "Which KPIs will the CDO care most about: revenue, AOV, or churn?" | "Should I include an exercise on indexing?" |
| **Likely proactive suggestions** | "Add a WAF and bot protection before the TV spot" | "Add a Looker Studio dashboard and a 'Black Friday' traffic simulator" | "Add a deliberately denormalized version for a 'spot the anomaly' exercise" |
| **What it *won't* waste time on** | Demo theatrics | Hardening, real payments, MFA | Payments, scaling |

### 10.2 Data pipeline: the PoC that became production (a classic)

**Week 1.** The WHY says: *"1-week PoC to win a BigQuery + Dataflow evaluation against a competitor. Synthetic data. Success = the customer's architect sees streaming ingestion and sub-minute dashboards."*

*Likely agent behavior:* a single Dataflow streaming template, a public sample dataset or generated events, minimal IAM, and a polished dashboard. It suggests a side-by-side latency comparison, because that's what wins evaluations.

**Month 3.** The customer signs and wants to "just promote the PoC". **If nobody updates the WHY, the agent keeps optimizing for a demo**: minimal IAM, no dead-letter queues, no data-retention logic, while engineers start pointing it at real data.

**The fix is a one-commit WHY update:**

```markdown
### Stakes & End State
- Production pipeline for <customer>'s EU retail data, so GDPR applies.
- Freshness SLA: 99.9% of events queryable within 5 minutes, because store managers act on it.
- Lifespan: multi-year. Data: real PII (customer IDs, emails).
- Trade-offs: correctness > compliance > cost > speed of delivery.
- Non-goals: demo theatrics; the PoC dashboard will be rebuilt.
```

*Likely agent behavior after the update:* it proposes a dead-letter queue, data residency in EU regions, column-level security or policy tags for PII, pseudonymized analytics fields, retention policies, alerting on freshness, and **a migration plan away from the PoC shortcuts**. It now recognizes its own earlier code as non-compliant, because it knows the new WHY.

> **Lesson:** the WHY is a living artifact. **When the reality changes, the WHY changes first.** The agent will follow.

### 10.3 Agent build: an executive demo vs. a regulated assistant

**Prompt (identical):** *"Build an ADK agent that answers questions about loan applications."*

| | 🎬 Executive briefing demo | 🏦 Regulated credit-decision assistant |
| :--- | :--- | :--- |
| **WHY (excerpt)** | `5-minute demo for a bank's leadership showing agentic AI on their (synthetic) data. Delight > completeness.` | `Assists loan officers at a regulated bank. Decisions must be explainable to applicants and auditors. Fair-lending rules apply. Correctness > explainability > latency.` |
| **Likely agent decisions** | One agent, a couple of mock tools, crisp answers, a good-looking UI | Tools return cited evidence; every recommendation includes reasons; no protected attributes in decision features; audit logging of tool calls; guardrails (e.g. Model Armor) on prompts and responses; human-in-the-loop confirmation before anything is recorded |
| **Likely suggestions** | "Add a voice mode for wow-factor" | "Add an evaluation set covering fairness edge cases before pilot" |

### 10.4 Before/after: a single prompt, with and without the WHY

**Without a WHY** (repo `AGENTS.md` has only commands and style rules):

> **You:** Add a CSV export to the orders page.
>
> **Agent (illustrative):** I'll add a server-side export endpoint with pagination for large datasets, role-based access control so only admins can export, audit logging of every export, rate limiting, and unit plus integration tests. Should exports be emailed asynchronously for datasets over 100k rows?

That's reasonable, generic, and expensive.

**With a WHY** (`AGENTS.md` says *"2-week BigQuery demo for a retail CDO; synthetic data; wow-factor > speed > polish; hardening is a non-goal"*):

> **You:** Add a CSV export to the orders page.
>
> **Agent (illustrative):** Since this is a demo for the CDO, I'll add a one-click "Export" button that downloads the current filtered view client-side, with no auth or rate limiting needed for synthetic data. Suggestion: also add an **"Open in BigQuery"** button next to it that runs the same query in BigQuery Studio. That's a nicer moment for showcasing analytics than a CSV. Want me to add it?

Same WHAT. Different WHY. **The second answer is cheaper *and* more valuable**, and it came with a suggestion that serves your actual goal.

### 10.5 Bonus: the Golden Circle *inside* agents you build (ADK)

For agents you ship, the product's WHY belongs in the agent's instructions. In ADK (verified against the installed `google-adk` package source [[22]](#ref22)):

- **`instruction`**: the agent's guidance. It supports `{state}` placeholders and dynamic `InstructionProvider` callables.
- **`static_instruction`**: content sent *literally* as the system instruction at the start of every request, designed for **context caching**. When it's set, `instruction` is sent after it as user content. A stable product WHY is the ideal static, cacheable content.
- **`global_instruction`** applied guidance across an entire agent tree, but it is **deprecated** in favor of the App-level **`GlobalInstructionPlugin`**. That's the place for a WHY shared by all sub-agents.

```python
from google.adk.agents import LlmAgent
from google.adk.apps import App
from google.adk.plugins.global_instruction_plugin import GlobalInstructionPlugin

PRODUCT_WHY = """\
WHY (read first):
- Purpose: help loan officers at a regulated bank review applications faster,
  so applicants get decisions in days, not weeks.
- Stakes: every recommendation must be explainable to applicants and auditors
  because fair-lending regulations apply. Never use protected attributes.
- Trade-offs: correctness > explainability > latency.
- When in doubt: say what evidence is missing and hand off to a human officer.
"""

loan_review_agent = LlmAgent(
    name="loan_review_agent",
    model="gemini-2.5-flash",
    static_instruction=PRODUCT_WHY,           # Stable WHY: cache-friendly system instruction
    instruction="The officer on duty is {user:officer_name}. Answer using the review tools.",
)

# Multi-agent apps: share one WHY across every sub-agent at the App level.
app = App(
    name="loan_review_app",
    root_agent=loan_review_agent,
    plugins=[GlobalInstructionPlugin(global_instruction=PRODUCT_WHY)],
)
```

> In practice you'd pick **one** home for the WHY, either `static_instruction` on a single agent or `GlobalInstructionPlugin` across a tree, rather than both. They're shown together here for comparison.

**So the Golden Circle for AI works at two levels:**
1. **Coding agents that build for you** → the WHY goes in `AGENTS.md`.
2. **Agents you build for others** → the product's WHY goes in the system instruction.

---

## 11. Anti-Patterns

| Anti-pattern | Example | Why it fails | Fix |
| :--- | :--- | :--- | :--- |
| **The vague WHY** | `We build high-quality software that delights users.` | Changes zero decisions; every project could claim it | Name the audience, the outcome, the stakes, and the trade-offs |
| **WHY bloat** | 3 pages of company history and vision at the top of `AGENTS.md` | Costs tokens on every turn, dilutes attention, and breeds conflicting instructions [[9]](#ref9) [[12]](#ref12) | ≤ ~15 lines inline; *Summary + Link* for the rest |
| **The stale WHY** | Still says "PoC" three months into production | The agent keeps optimizing for the old reality ([Section 10.2](#102-data-pipeline-the-poc-that-became-production-a-classic)) | Review the WHY at every milestone; the WHY changes first |
| **WHY vs. HOW conflict** | WHY: `demo, speed matters`; HOW: `100% test coverage required` | The agent must guess which one wins | Make trade-off priorities explicit; scope strict HOW rules to the folders that need them |
| **Naked constraints** | `Must be SOC 2 compliant.` | Followed literally; no generalization to unlisted risks | Attach the *because*: what obligation, what data, what audience |
| **Demo leakage** | A "hardening is a non-goal" demo silently becomes the base of a production system | Shortcuts ship to prod | State the lifespan and "never deploy with real data" in the WHY; add visible `NOT FOR PRODUCTION` markers |
| **WHY only in chat** | You explain the WHY in a session and never write it down | Gone next session, and invisible to teammates and their agents | Persist it in `AGENTS.md` (project) or the spec (feature) |
| **The codebase tour posing as a WHY** | A long "architecture overview" in place of a WHY | Overviews measured as unhelpful [[9]](#ref9); agents can read the code themselves | Write what the code *can't* tell the agent: purpose, stakes, trade-offs |

---

## 12. The Golden Circle for AI Canvas

Use this one-page canvas before you start any agent-assisted project, feature, or demo:

```text
┌──────────────────────────────── THE GOLDEN CIRCLE FOR AI ────────────────────────────────┐
│ WHY: PURPOSE        We are building ______ for ______ so that ______.                    │
│                     Context: startup | demo | PoC | workshop | internal | production     │
│ WHY: STAKES &       Compliance/regulatory: ______ because ______                         │
│ END STATE           Scale/performance:     ______ because ______                         │
│                     Lifespan & data:       ______   Trade-offs: __ > __ > __ > __        │
│                     Non-goals: ______ because ______   When in doubt: ______             │
├──────────────────────────────────────────────────────────────────────────────────────────┤
│ HOW                 Stack, conventions, commands, chosen controls (derived from the WHY) │
├──────────────────────────────────────────────────────────────────────────────────────────┤
│ WHAT                The task / feature / spec for this session                           │
├──────────────────────────────────────────────────────────────────────────────────────────┤
│ WHERE IT LIVES      Project → root AGENTS.md (top) · Area → nested AGENTS.md ·           │
│                     Feature → spec ## Why · Task → one sentence · Product agent → system │
│                     instruction                                                          │
└──────────────────────────────────────────────────────────────────────────────────────────┘
```

### Checklist

- [ ] My root `AGENTS.md` starts with a `## Why` section.
- [ ] It has both layers: **Purpose** and **Stakes & End State**.
- [ ] Every constraint carries its **because**.
- [ ] It lists **trade-off priorities** and **non-goals**.
- [ ] It's ≤ ~15 lines, or uses *Summary + Link* with a read trigger.
- [ ] Tools that don't read `AGENTS.md` are bridged (`context.fileName`, `@AGENTS.md`, or a symlink).
- [ ] The WHY was updated at the last milestone (demo → pilot → production).
- [ ] Agents I *ship* have their own product WHY in their system instruction.

### Closing

Simon Sinek showed that people don't buy *what* you do; they buy *why* you do it. AI agents don't *buy* anything, but they **decide** constantly, in every gap your instructions leave open. Give them the WHAT and they'll do the task. Give them the HOW and they'll do it your way. **Give them the WHY and they'll make the hundred decisions you never wrote down the way you would have made them, and tell you what you forgot to ask for.**

**Start with WHY. Write it down. Put it where every agent will read it.**

— *Eri Santos*

---

## 13. References

<a id="ref1"></a>1. Simon Sinek, *How Great Leaders Inspire Action*, TEDx Puget Sound (2009). https://www.ted.com/talks/simon_sinek_how_great_leaders_inspire_action
<a id="ref2"></a>2. Simon Sinek, *Start With Why: How Great Leaders Inspire Everyone to Take Action* (Portfolio, 2009). https://simonsinek.com/videos/ted-talks
<a id="ref3"></a>3. AGENTS.md: a simple, open format for guiding coding agents. https://agents.md/
<a id="ref4"></a>4. Anthropic, *Effective context engineering for AI agents*. https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents
<a id="ref5"></a>5. Anthropic, *Claude prompting best practices*: "Add context to improve performance". https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices
<a id="ref6"></a>6. Andrej Karpathy, post on "context engineering" over "prompt engineering" (June 2025). https://x.com/karpathy/status/1937902205765607626
<a id="ref7"></a>7. Thoughtworks, *Engineering the harness: a practical pattern for reliable coding agents*. https://www.thoughtworks.com/insights/blog/architecture/engineering-the-harness-a-practical-pattern-for-reliable-coding-agents
<a id="ref8"></a>8. Endor Labs, *Harness engineering: how to make AI coding agents reliable and secure*. https://www.endorlabs.com/learn/harness-engineering-how-to-make-ai-coding-agents-reliable-and-secure
<a id="ref9"></a>9. T. Gloaguen et al., *Evaluating AGENTS.md: Are Repository-Level Context Files Helpful for Coding Agents?*, arXiv:2602.11988 (2026). https://arxiv.org/abs/2602.11988
<a id="ref10"></a>10. J. L. Lulla et al., *On the Impact of AGENTS.md Files on the Efficiency of AI Coding Agents*, arXiv:2601.20404 (2026). https://arxiv.org/abs/2601.20404
<a id="ref11"></a>11. P. Khatri, *Do Context Files Help Coding Agents? A Two-Agent Ablation Study on Real Repositories*, arXiv:2607.27250 (2026). https://arxiv.org/abs/2607.27250
<a id="ref12"></a>12. H. V. F. dos Santos et al., *Configuration Smells in AGENTS.md Files: Common Mistakes in Configuring Coding Agents*, arXiv:2606.15828 (2026). https://arxiv.org/abs/2606.15828
<a id="ref13"></a>13. Kiro, *Steering* documentation. https://kiro.dev/docs/steering/
<a id="ref14"></a>14. GitHub Spec Kit, *Spec-Driven Development*. https://github.com/github/spec-kit/blob/main/spec-driven.md
<a id="ref15"></a>15. Birgitta Böckeler, *Understanding Spec-Driven-Development: Kiro, spec-kit, and Tessl*, martinfowler.com. https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html
<a id="ref16"></a>16. Gemini CLI, *GEMINI.md: provide context*. https://geminicli.com/docs/cli/gemini-md/
<a id="ref17"></a>17. *Intent (military)*, Wikipedia (citing U.S. FM 3-0, British Army doctrine, NATO AJP-01). https://en.wikipedia.org/wiki/Intent_(military)
<a id="ref18"></a>18. U.S. Joint Chiefs of Staff, *Mission Command White Paper* (2012). https://www.jcs.mil/Portals/36/Documents/Doctrine/concepts/cjcs_wp_missioncommand.pdf
<a id="ref19"></a>19. Google, *Gemini for Google Workspace Prompting Guide*. https://services.google.com/fh/files/misc/gemini_for_workspace_prompt_guide_october_2024_digital_final.pdf
<a id="ref20"></a>20. Google AI Studio, *Prompt design strategies*. https://aistudio.google.com/docs/prompting-strategies
<a id="ref21"></a>21. Google Agent Development Kit, *LLM Agents*. https://google.github.io/adk-docs/agents/llm-agents/
<a id="ref22"></a>22. `google-adk` package source: `google/adk/agents/llm_agent.py` and `google/adk/plugins/global_instruction_plugin.py` (verified on `google-adk` 2.0.0 and 2.9.0).

---

*The Golden Circle and "Start With Why" are concepts by Simon Sinek, used here with attribution. "The Golden Circle for AI" is Eri Santos's adaptation for AI engineering.*
