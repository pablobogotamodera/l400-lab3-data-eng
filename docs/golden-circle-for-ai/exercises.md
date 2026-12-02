# The Golden Circle for AI, by Eri Santos: Exercises

> Companion exercises for the [article](README.md) and [talk](talk-outline.md). Exercises 1–2 warm up, 3–4 are the core skill, and 5–6 cover placement and maintenance.
> **Suggested use:** Exercise 3 works as the live in-talk activity (about 8 min). The rest are take-home or workshop material.
> Reference answers are at the end of each exercise. Try first, then compare.

---

## Exercise 1: Spot the rings

For each prompt, label every phrase as **WHAT**, **HOW**, or **WHY**, and note which ring is **missing**.

1. *"Create a FastAPI service with a `/recommendations` endpoint using Vertex AI Vector Search."*
2. *"Write a Dataform pipeline that deduplicates orders. Use incremental tables. The finance team closes the books on the 3rd, so late data must never be silently dropped."*
3. *"Build a Streamlit dashboard of churn by region so the customer's VP of Retention can decide where to spend next quarter's budget."*
4. *"Refactor the ingestion module to use async I/O."*
5. *"Add Model Armor screening to the chatbot. We're piloting with a healthcare provider, so patient data could appear in prompts."*

<details>
<summary><strong>Reference answers</strong></summary>

| # | WHAT | HOW | WHY | Missing |
| :---: | :--- | :--- | :--- | :--- |
| 1 | `/recommendations` endpoint | FastAPI, Vertex AI Vector Search | none | **WHY** (who is it for? demo or production? latency target?) |
| 2 | Pipeline that deduplicates orders | Dataform, incremental tables | "Finance closes the books on the 3rd, so late data must never be silently dropped" (a stake with its because) | Purpose is implied but partial; fine for a feature-level WHY |
| 3 | Streamlit churn-by-region dashboard | Streamlit | "so the VP of Retention can decide where to spend next quarter's budget" | HOW is light (OK; the agent can derive it) |
| 4 | Refactor ingestion | async I/O | none | **WHY** (throughput? latency? cost? This changes *what kind* of refactor is right) |
| 5 | Add Model Armor screening | Model Armor | "healthcare pilot, so patient data could appear in prompts" | Mostly complete. You could add lifespan (pilot) and trade-offs (block vs. flag?) |

**Takeaway:** prompts 1 and 4 are the most common shape in real life: WHAT + HOW, no WHY.
</details>

---

## Exercise 2: Predict the gap-fill

The repo has **no WHY anywhere**. The prompt is:

> *"Build a chatbot that answers questions about our product documentation."*

**a)** List at least **six** judgment calls the agent will make that the prompt doesn't specify.
**b)** For each one, predict what a typical agent will choose *without* a WHY.
**c)** Now assume the WHY is: *"A 20-minute demo for a prospect evaluating Vertex AI Search vs. a competitor; public docs only; success = accurate cited answers and a visibly fast response."* Which predictions change?

<details>
<summary><strong>Reference answer (illustrative)</strong></summary>

| Judgment call | Likely default without a WHY | With the demo WHY |
| :--- | :--- | :--- |
| Retrieval stack | A self-built RAG (chunking + embeddings + vector DB) | A managed search/RAG product that matches the evaluation (e.g. Vertex AI Search), because the WHY names it |
| Citations | Maybe | **Always**, because success = cited answers |
| Auth | User login, RBAC | None: public docs, demo |
| Latency work | Not prioritized | Prioritized (streaming responses, warm instances), because "visibly fast" is a success criterion |
| Evaluation | Unit tests | A small golden Q&A set mirroring the prospect's likely questions |
| UI | Minimal | A polished chat UI with source previews, for the demo moment |
| Suggestions | "Add conversation memory, analytics" | "Add a side-by-side latency/citation comparison view for the evaluation" |

**Takeaway:** the WHY changed most of the decisions *and* changed what a good suggestion looks like.
</details>

---

## Exercise 3: Write a two-layer WHY for your current engagement

Pick a real project or customer engagement you're working on now. Using the [template](templates/AGENTS.why-template.md), write a `## Why` block with:

- **Purpose:** what, for whom, so that what outcome; context (demo, PoC, pilot, production…)
- **Stakes & End State:** at least one compliance/regulatory line (or explicitly `none` with a reason), one scale/performance line, lifespan & data, trade-off priorities, non-goals, and "when in doubt"

**Constraints:** ≤ 15 lines. Every constraint has a *because*. Use no real customer names in shared materials (use a fictional placeholder).

**Pair-share (live version):** swap with a neighbor. They answer: *"Name two decisions an agent would now make differently."* If they can't name two, the WHY is too vague.

<details>
<summary><strong>Reference example</strong></summary>

```markdown
## Why (read this first)

### Purpose
- We are building: a GenAI claims-triage assistant for a (fictional) insurer's adjusters so that
  simple claims are routed in minutes instead of days.
- Context: 6-week pilot (one region, 20 adjusters) before a production decision.

### Stakes & End State
- Compliance/regulatory: claims contain PII and health data, so the insurer's data-handling policy and
  applicable privacy law apply; no data leaves the customer's GCP project.
- Scale/performance: ~500 claims/day in the pilot; triage under 30 s, because adjusters work live queues.
- Lifespan & data: 6-week pilot that may become production; real PII.
- Trade-off priorities: correctness > auditability > latency > UI polish.
- Non-goals: full automation (a human always decides) because the pilot is measuring assistive value.
- When in doubt: route to a human and log why.
```

Two decisions that change: (1) the agent will design for audit logs and human-in-the-loop from day one; (2) it won't take "demo shortcuts" with PII, because lifespan says this may become production.
</details>

---

## Exercise 4: Give the naked constraints their *because*

Rewrite each naked constraint with a plausible *because*, then name **one unlisted risk** the agent could now catch.

1. `Must be HIPAA compliant.`
2. `p95 latency must be under 200 ms.`
3. `Do not use any external APIs.`
4. `Tests are optional.`
5. `All infrastructure must be in europe-west4.`

<details>
<summary><strong>Reference answers</strong></summary>

| # | With a *because* | Unlisted risk the agent can now catch |
| :---: | :--- | :--- |
| 1 | "We process patient records for a U.S. healthcare provider, so HIPAA applies." | PHI leaking into application logs, error trackers, or LLM prompts sent to an unapproved service |
| 2 | "The recommendations call is on the checkout page's critical path, so p95 must be under 200 ms." | A "harmless" synchronous call to a slow enrichment API added to the same path |
| 3 | "The customer's environment has no internet egress (VPC Service Controls), so external APIs will fail in production." | A dependency that downloads models or fonts at runtime; a telemetry SDK phoning home |
| 4 | "This is a 3-day throwaway demo, so tests are optional, but the demo reset script must work every time." | The agent skips unit tests yet adds a smoke test for the one thing that would embarrass you on stage |
| 5 | "Data residency: the customer's regulator requires EU storage, so everything stays in europe-west4." | A multi-region bucket, a global load balancer log sink, or a US-only managed service default |

**Takeaway:** the because turns a rule into a *goal* the agent can reason about, so it extends the rule to cases you didn't list.
</details>

---

## Exercise 5: Where does this WHY live?

For each scenario, choose the best home: **(A)** one sentence in the prompt, **(B)** a `## Why` in a feature spec, **(C)** a nested `AGENTS.md`, **(D)** the root `AGENTS.md`, **(E)** *Summary + Link* (`AGENTS.md` summary → `docs/WHY.md`), or **(F)** the system instruction of an agent you ship.

1. "This whole repo is a 2-week customer demo with synthetic data."
2. "This `workshops/` folder is teaching material: clarity beats cleverness."
3. "I need this bug fixed in the next hour because the demo starts at 2 p.m."
4. "The new refund-report feature exists because finance needs it for SOX audits."
5. "Our project's WHY has grown to 3 pages: personas, compliance matrix, success metrics, decision history."
6. "The customer-facing support agent must always escalate legal questions to humans because of liability."
7. "This `legacy/` folder is frozen pending decommission; only security fixes are allowed."
8. "Everyone on the team (and every agent) must know we're subject to PCI DSS."

<details>
<summary><strong>Reference answers</strong></summary>

| # | Answer | Why |
| :---: | :--- | :--- |
| 1 | **D** | Project-wide, every interaction |
| 2 | **C** | Scoped to one folder; the closest `AGENTS.md` wins |
| 3 | **A** | One-turn urgency; don't pollute persistent context |
| 4 | **B** | Feature-level motivation; belongs with the spec |
| 5 | **E** | Too big to inline; keep a decision-critical summary + a link with a read trigger |
| 6 | **F** | It's the WHY of a product agent, not of the coding agent (e.g. ADK `static_instruction`) |
| 7 | **C** | Folder-scoped stake + non-goal |
| 8 | **D** | A project-wide stake; one line with its because in the root `## Why` |
</details>

---

## Exercise 6: Spot the anti-patterns

Review this `AGENTS.md` excerpt and identify **at least five** anti-patterns. Then rewrite it.

```markdown
# AGENTS.md
## About us
Founded in 2009, we are passionate about building world-class software that delights users
and pushes boundaries. Our architecture consists of 14 microservices (see the diagram) ...
[two more pages of company history and architecture overview]

## Rules
- Must be SOC 2 compliant.
- 100% test coverage on every change.
- Move fast; this is a PoC.
- Never store data outside the US.
```

<details>
<summary><strong>Reference answer</strong></summary>

**Anti-patterns:**
1. **Vague WHY:** "world-class software that delights users" changes no decision.
2. **WHY bloat / codebase tour:** pages of history and architecture overview; overviews were measured as unhelpful, and bloat costs tokens on every turn.
3. **Naked constraints:** "SOC 2", "never store data outside the US", each with no because.
4. **WHY vs. HOW conflict:** "100% coverage on every change" vs. "move fast; this is a PoC". Which wins?
5. **Stale-WHY risk:** "this is a PoC", with no lifespan or review date, so it will silently outlive the PoC.
6. **Missing trade-offs and non-goals:** no tie-breaker for judgment calls.

**Rewrite:**

```markdown
## Why (read this first)
### Purpose
- We are building: a usage-analytics PoC for (fictional) Acme's product team so that they can decide by
  <date> whether to fund a production build.
- Context: 4-week PoC; reviewed at the go/no-go meeting.
### Stakes & End State
- Compliance/regulatory: Acme requires SOC 2-aligned controls on anything touching their tenant
  because their customers' contracts demand it; limit scope by using synthetic data only.
- Data residency: US regions only, because Acme's customer contracts require US storage.
- Lifespan & data: 4 weeks; synthetic data; if the PoC is approved, this WHY will be rewritten.
- Trade-off priorities: speed of learning > correctness > polish.
- Non-goals: 100% test coverage (smoke tests on the demo path only) because the code will be rebuilt.
- When in doubt: choose the simplest option that answers the go/no-go question.
- Architecture docs: [docs/architecture.md](docs/architecture.md). Read only when changing service boundaries.
```
</details>

---

## Stretch Challenge (optional): Run your own before/after

Pick a small, open-ended feature request in a sandbox repo. Run it through your coding agent twice: once with no WHY, and once with a two-layer `## Why` at the top of `AGENTS.md`. Compare:

- the clarifying questions it asked,
- the assumptions it stated (or silently made),
- the proactive suggestions it offered, and
- the effort it spent on things your WHY marked as non-goals.

Results will vary between runs and models. The point is to *see* the WHY at work in your own tooling.
