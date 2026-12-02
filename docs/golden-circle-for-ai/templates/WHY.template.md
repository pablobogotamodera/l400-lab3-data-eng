<!--
  The Golden Circle for AI, by Eri Santos: full WHY document template
  Use when your WHY outgrows about 15 lines in AGENTS.md ("Summary + Link" pattern).
  Save as docs/WHY.md (or similar). Keep the short summary in AGENTS.md (Section 0 below)
  and LINK to this file with a read trigger. Update both in the same commit.
  Guide: ../README.md#93-when-your-why-outgrows-agentsmd-the-summary--link-pattern
-->

# WHY: <Project Name>

> **Owner:** <name / team> · **Last reviewed:** <YYYY-MM-DD> · **Current phase:** <demo | PoC | pilot | production>
>
> This document is the single source of truth for *why* this project exists. Coding agents and humans
> should read it **before planning a new feature or making an architectural decision**.

## 0. Summary to paste into `AGENTS.md`

```markdown
## Why (summary: read this first)
- Building: <what> for <audience> so that <outcome>.
- Stakes: <top 1–2 stakes with their because>; <lifespan>; <data sensitivity>.
- Trade-offs: <a > b > c>.
- Non-goals: <top non-goal> because <reason>.
- When in doubt: <default behavior>.
- Full WHY: [docs/WHY.md](docs/WHY.md). **Read it before planning a new feature or making an architectural decision.**
```

## 1. Purpose

- **We are building:** <what>
- **For:** <primary audience / users>
- **So that:** <the outcome that matters>
- **Context:** <startup launch | customer demo | PoC | workshop | internal tool | production migration>
- **Why now:** <the trigger: deadline, event, customer evaluation, regulation>

## 2. Audience & Personas

| Persona | What they need | What would delight them | What would lose them |
| :--- | :--- | :--- | :--- |
| <e.g. Customer CDO> | <...> | <...> | <...> |
| <e.g. Store manager> | <...> | <...> | <...> |

## 3. Stakes & End State

Every stake carries its **because**.

| Stake | Requirement | Because |
| :--- | :--- | :--- |
| Compliance / regulatory | <e.g. PCI DSS> | <e.g. we accept card payments directly> |
| Privacy | <e.g. GDPR> | <e.g. we serve EU residents> |
| Scale / performance | <e.g. 2,000 concurrent users; p95 < 300 ms> | <e.g. TV campaign at launch> |
| Availability / freshness | <e.g. 99.9% of events queryable within 5 min> | <e.g. store managers act on it hourly> |
| Lifespan | <2 weeks / multi-year> | <...> |
| Data sensitivity | <synthetic / real PII / regulated> | <...> |

**End state (what must be true when we're done):**
- <condition 1>
- <condition 2>

## 4. Success Metrics

- <metric>: <target> (measured by <how>)
- <metric>: <target> (measured by <how>)

## 5. Trade-off Priorities

`<a> > <b> > <c> > <d>`, applied as the tie-breaker for every judgment call.

## 6. Non-Goals

- <non-goal> because <reason>
- <non-goal> because <reason>

## 7. When in Doubt

- <ask first | prefer X | optimize for Y>
- Escalate to <owner> when <condition>.

## 8. Decision History (WHY changes)

| Date | Change to the WHY | Reason |
| :--- | :--- | :--- |
| <YYYY-MM-DD> | <e.g. PoC → production; GDPR added; demo shortcuts now out of bounds> | <e.g. customer signed; real EU data incoming> |

> Disclaimer: naming a compliance framework here makes agents *aware* of the obligation. It does not make the system compliant.
