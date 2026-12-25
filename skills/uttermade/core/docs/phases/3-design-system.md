# Phase 3: Design system

> When the `Preset` setting in `AGENTS.md` names a preset that has its own
> version of this playbook (`uttermade/presets/<preset>/phases/3-design-system.md`),
> follow that one instead.

## Goal

Give the product its own identity and a complete set of building blocks
before features are built, so that every feature looks, behaves and speaks
the same way from the first day. The design system is built from the real
screens and outputs of the first release, never from a generic kit.

## Inputs

- The vision, the domain glossary and the feature map from discovery.
- The design principles in [`docs/design/README.md`](../design/README.md)
  and the method the adopted preset added in Phase 2 (`docs/design/method.md`
  and its companion documents), which say what the design system concretely
  consists of for this kind of product.

## Steps

1. **Brand and feel conversation**, one question at a time:
   - three to five words for how the product should feel, and three it
     must never feel like;
   - the context of use: for hours a day at a desk, or in quick glances on
     a phone? This decides how dense the interface can be;
   - products, in any field, whose look or feel they like or dislike, and
     what exactly they like or dislike (ask for screenshots or links);
   - colours they associate with their work, or must avoid;
   - the name, and whether a logo exists or is needed;
   - the tone of voice of the product's text: formal or familiar, and the
     words their users use.
2. **Show two or three directions.** Each direction is a genuinely
   different answer to the conversation, applied to the same real screen
   or output from the first release, with realistic invented content. Show
   them rendered, side by side, never described in words. The Product Owner
   picks one or mixes elements; iterate once or twice.
3. **Foundations.** Turn the chosen direction into the foundations the
   preset's method defines (for a visual product: colour, type, spacing,
   shape, elevation, motion), each one a named token, each verified for
   accessibility.
4. **Identity assets.** The logo or wordmark, the icon and any other asset
   the medium needs.
5. **Components.** List the components the first-release features need,
   from the feature map. Each one passes the component Definition of Ready,
   is built, passes the component Definition of Done, and appears in the
   live catalog.
6. **Layouts and states.** The recurring page or screen layouts, and the
   shared empty, loading and error states.
7. **Writing style.** Voice and tone, the words to use and to avoid (from
   the domain glossary), and the formats for dates, numbers and units.
8. **Review.** Walk the Product Owner through the live catalog, run the
   anti-generic checklist, and ask for approval.

## Outputs

- The design documents in `docs/design/`, complete: foundations,
  components, writing style, and the method from the preset.
- The identity assets.
- The foundations and components built into the product, visible in the
  live catalog.
- Decision records for the identity choices.

## Exit criteria

- The Product Owner has approved the direction and the live catalog.
- Every component the first release needs has passed its Definition of
  Done.
- The anti-generic checklist of the preset passes.
- The quality gate passes, and `sh scripts/check-docs.sh` ends with
  `All good.`

## What the Product Owner does

Describes the feel they want, shares references, chooses between rendered
directions and approves the catalog. Their taste decides; the agent makes it
consistent, accessible and complete.

## Common mistakes

- A generic look: the default font, colours and components of a popular kit
  are what make a product look generated.
- Designing abstract components that no first-release screen needs.
- Too many directions, or directions that differ only in colour.
- Placeholder text instead of realistic content.
- Components without their empty, error and loading states.
- Colour used for decoration instead of meaning.
