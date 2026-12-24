# Concerns <!-- omit from toc -->

This is a lightweight index, not a duplicate issue tracker. Each row
supplies priority, a short label, kind, authoritative link, and status;
the details remain in the authoritative source.

| Priority | Concern | Kind | Source | Status |
|---|---|---|---|---|
| P1 | Native execution remains unverified on macOS, Windows and BSD | Quality | [platform_support.md](../platform_support.md), Validation notes | Open |
| P2 | Crate name must be rechecked before publication | Design | [roadmap.md](../roadmap.md), Phase A | Open |
| P2 | Public API and result/status convention are not frozen | Design | [S003](../specifications.md#s003-public-api-and-result-semantics) | Open |
| P3 | Optional Rust sysinfo/psutil cross-checks remain manual | Quality | [F003](../features/F003.md), Verification layers | Open |

## Adding a concern

- P1: blocks normal use, threatens correctness, breaks CI or release,
  or creates material risk;
- P2: important and actionable but not immediately blocking;
- P3: worthwhile maintenance or improvement with limited current impact.

Kinds: Bug, Debt, Design, Quality. The Source column points to the
authoritative place — an issue, a pull request, a proposal, a generated
report. A closed concern is removed or marked closed according to the
project's desired history policy.
