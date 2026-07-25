---
name: branch-and-pr-hygiene
description: >-
  Use when committing, branching, or merging work. Keeps the main branch always
  stable, does all work on short-lived branches (git's branches, or the
  equivalent in your version-control tool) that merge back through a small,
  reviewed change (git's pull request, or the equivalent), never commits directly
  to the main branch, and keeps each merged change scoped to one concern.
---

# Branch & merge hygiene

- **Main stays stable.** The main branch (git's `main`, or the equivalent in
  whatever version-control tool you use) is always in a working, releasable
  state. All work happens on short-lived branches (git's branches, or the
  equivalent) and merges back through a reviewed change — git's pull request
  (PR), or the equivalent. **Never commit directly to the main branch** — the
  only carve-out is genuine impossibility, and it's noted when used.
- **The reviewed merge is the record.** That pull request — or your tool's
  equivalent — is both where the work is reviewed and the record of what merged.
  Keep it **scoped**: group conceptually related work into one branch and merge
  rather than scattering it across many tiny ones, and don't let a single merge
  sprawl across unrelated concerns.

For how the merge's *title* feeds versioning and release automation, see the
`release-and-versioning` skill.
