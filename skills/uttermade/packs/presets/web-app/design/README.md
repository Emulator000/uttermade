# Design method: web-app

This is how the design system of a `web-app` product is built and kept,
adopted from the Uttermade `web-app` preset in Phase 2. It applies the
principles of `docs/design/README.md` to a web application used in a
browser.

## What the design system consists of

| Part | Where it lives | Described in |
|------|----------------|--------------|
| Foundations: colour, type, spacing, shape, elevation, motion, layout | `app/design-system/tokens.css`, as Tailwind theme tokens | `docs/design/foundations.md` |
| Components, from simple controls to patterns | `app/design-system/components/` | `docs/design/components.md` |
| Identity: the chosen direction, fonts, logo, icons | `public/` and the tokens | `docs/design/identity.md`, written in Phase 3 |
| Writing style: voice, vocabulary, formats | the product's text | `docs/design/writing-style.md`, written in Phase 3 |
| The live catalog | the `/catalog` page, in development | this document |

The code is the source of truth for every value: the documents explain the
roles, the rules and the reasons, and the catalog shows the result. A value
is never written in two places.

## The live catalog

The `/catalog` page, available in development, shows every token and every
component in every state, with realistic content in the users' language. It
is what the Product Owner looks at to approve the design system, and what
the agent checks against when building features. A component that is not
in the catalog does not exist yet.

## How Phase 3 runs for a web application

1. **Conversation.** Follow the brand and feel conversation in the Phase 3
   playbook. Ask for screenshots or links of products the Product Owner
   likes and dislikes, and write down what exactly they like in each.
2. **Directions.** Build two or three directions as real pages, rendered by
   the application on a temporary development route, each applying one
   direction to the same first-release screen with realistic invented
   content. Take screenshots at phone and desktop widths and show them side
   by side. Each direction differs in typography, colour, density and shape,
   not in colour alone.
3. **Choice.** The Product Owner chooses or mixes. Iterate at most twice,
   then remove the temporary route.
4. **Foundations.** Replace the provisional tokens with the chosen
   direction's tokens, following `docs/design/foundations.md`, and verify
   every text and background pair for contrast.
5. **Identity.** Self-host the chosen fonts, choose one icon family, and
   create the logo or wordmark as SVG, the favicon and the application
   icons. Record the choices and their licences in
   `docs/design/identity.md`.
6. **Components.** For each component the first-release features need, pass
   the component Definition of Ready, build it with React Aria Components,
   tokens and `tailwind-variants`, add it to the catalog in every state, and
   pass the component Definition of Done.
7. **Layouts and shared states.** Build the application shell, the page
   layouts the feature map needs, and the shared empty, loading and error
   states.
8. **Writing style.** Write `docs/design/writing-style.md`: the voice, the
   words from the domain glossary, the words to avoid, and the formats for
   dates, times, numbers and units in the users' locale.
9. **Review.** Run `docs/design/anti-generic.md` against the catalog, then
   walk the Product Owner through it and ask for approval.

## Companion documents

- `docs/design/foundations.md`: the roles and rules of every foundation.
- `docs/design/components.md`: how components are organised, built and
  named, and the states each must declare.
- `docs/design/accessibility.md`: the WCAG 2.2 AA requirements and how they
  are checked.
- `docs/design/anti-generic.md`: the checklist against a generated look.
- `docs/design/definition-of-ready.md` and
  `docs/design/definition-of-done.md`: the two gates every component passes.
