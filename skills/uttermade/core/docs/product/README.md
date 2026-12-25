# Product

This section says what the product is and what it does, in words the
Product Owner can read and approve. It is written during
[discovery](../phases/1-discovery.md) and grows with every feature.

| Document | What it holds | Written in |
|----------|---------------|------------|
| `vision.md` | The problem, the people, how they work today, goals, non-goals, anti-goals, constraints and success signals. | Phase 1 |
| `domain.md` | The domain glossary: each term in the Product Owner's language, its meaning, the English name the code uses, and the rules of the field with their sources. | Phase 1, then kept current |
| `feature-map.md` | Every capability, grouped by area, marked "First release", "Later" or "Not planned", in build order. | Phase 1, then kept current |
| [`features/`](./features/README.md) | One specification per Medium or Large feature. | Phase 4 |

Each document starts from its template in [`../templates/`](../templates/),
or from the preset's own version of it, when it has one (section 7 of
[`AGENTS.md`](../../AGENTS.md)).
Until discovery has written them, `vision.md`, `domain.md` and
`feature-map.md` do not exist.
