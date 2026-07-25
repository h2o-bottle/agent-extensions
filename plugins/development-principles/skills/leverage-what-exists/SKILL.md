---
name: leverage-what-exists
description: >-
  Use when about to add a dependency, hand-roll something a maintained library
  already does, deviate from a language or ecosystem convention, or extract a
  shared abstraction. Prefers tried-and-true libraries, house conventions, and
  the Rule of Three.
---

# Leverage what already exists

Defer maintenance outward; don't reinvent.

- **Prefer tried-and-true, actively-maintained third-party libraries over
  hand-rolling** — but avoid stale libraries near sunset.
- **Follow the established conventions** of the language and its ecosystem, even
  the unintuitive ones. The house style is the community's style first.
- **Rule of Three.** Don't extract a shared abstraction or library until a
  genuine second (really, third) consumer exists. Premature sharing couples
  things that only looked alike.
