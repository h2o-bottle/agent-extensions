---
name: version-control-discipline
description: >-
  Use when committing, branching, opening or titling a pull request,
  squash-merging, versioning, or cutting a release. Keeps main stable, work on
  scoped branch PRs, Conventional-Commit titles, and versions derived rather than
  chosen; pre-1.0 breaks land clean.
---

# Version control & delivery discipline

- **Trunk-based.** The main branch is always stable. All work happens on
  branches and merges back via pull request. **Never commit directly to main** —
  the only carve-out is genuine impossibility, and it's noted when used.
- **PRs are the review surface** and the record of what merged. Keep a PR
  **scoped** — batch conceptually related work into one branch/PR rather than
  scattering it across many tiny ones, and don't let one PR sprawl across
  unrelated concerns.
- **Conventional-Commit PR titles, squash-merge.** The squashed title becomes the
  subject on main, which release automation reads to compute the version and
  changelog. A malformed or mis-typed title silently drops the change from
  release automation — so it's a hard CI gate, not a nicety.
- **The version is derived, not chosen** — from the commit types since the last
  release, not hand-picked.
- **Pre-1.0: break cleanly.** Before the first stable release, breaking changes
  land with no aliases, shims, or deprecation cycles — just marked breaking so
  the changelog carries the callout. Compat machinery for a tool with no external
  users is pure cost. Crossing to 1.0 is a **deliberate act**, guarded so
  ordinary traffic can't drift across it; the stance is re-examined *at* 1.0.
