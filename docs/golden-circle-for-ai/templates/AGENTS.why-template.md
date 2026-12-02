<!--
  The Golden Circle for AI, by Eri Santos: AGENTS.md WHY template
  Copy everything below the line to the TOP of your repository's root AGENTS.md.
  Keep it to roughly 15 lines or fewer. Every line should change a decision the agent makes.
  If it grows beyond that, use the "Summary + Link" pattern with WHY.template.md.
  Guide: ../README.md#9-the-template-and-what-to-do-when-your-why-outgrows-it
-->

## Why (read this first)

### Purpose
- We are building: <what> for <audience> so that <outcome>.
- Context: <startup launch | customer demo | PoC | workshop | internal tool | production migration>.

### Stakes & End State
- Compliance/regulatory: <framework or law, e.g. PCI DSS / GDPR / HIPAA / none> because <reason>.
- Scale/performance: <target, e.g. 2,000 concurrent users, p95 < 300 ms> because <reason>.
- Lifespan & data: <2 weeks | 1 semester | multi-year>; <synthetic | real PII | regulated data>.
- Trade-off priorities: <e.g. security > correctness > speed > polish>.
- Non-goals: <what NOT to spend effort on> because <reason>.
- When in doubt: <ask first | prefer X | optimize for Y>.

<!--
  ─────────────────────────────── FILLED EXAMPLE (delete before use) ───────────────────────────────

## Why (read this first)

### Purpose
- We are building: a real-time retail analytics demo for a (fictional) retailer's CDO so that
  they see live revenue and churn insights powered by BigQuery in a 15-minute meeting.
- Context: customer demo.

### Stakes & End State
- Compliance/regulatory: none. All data is synthetic, so no PII or payment data may ever be added.
- Scale/performance: dashboards refresh in under 5 s on stage, because latency kills the "wow" moment.
- Lifespan & data: 2 weeks; synthetic data only; must NEVER be deployed with real data.
- Trade-off priorities: wow-factor > speed of delivery > code polish.
- Non-goals: security hardening, multi-tenancy, and test coverage beyond smoke tests, because it's a throwaway demo.
- When in doubt: optimize for the live demo flow; ask before adding new infrastructure.
-->
