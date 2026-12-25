# Design

The design system is the set of rules and building blocks that gives the
product a consistent look, behaviour and voice. It is built in
[Phase 3](../phases/3-design-system.md), from the real screens and outputs
of the first release.

This document states the principles that hold for every kind of product.
What the design system concretely consists of depends on the medium (a web
application, a mobile app, a command-line tool, a set of printed documents),
so the adopted preset adds its own method in Phase 2.

## Principles

1. **One system, used everywhere.** Every visual value (a colour, a size, a
   distance) and every recurring pattern is defined once and reused. Nothing
   is designed "just for this screen".
2. **Every state is designed.** Each component and screen declares what it
   shows when it is normal, focused, disabled, empty, loading, in error, or
   filled with unusually long content. A missing empty state is a screen
   that will break the first day the data is not there.
3. **Accessible by default.** The product is usable with a keyboard alone,
   readable with enough contrast, understandable by screen readers, and
   respectful of a person's reduced-motion settings. The concrete standard
   for visual products is WCAG 2.2 level AA.
4. **Real content.** Designs use realistic content in the product's real
   language, never placeholder text. Realistic content shows the long
   names, the empty fields and the large numbers that placeholder text
   hides.
5. **Meaning before decoration.** Colour, weight and motion carry meaning
   (status, emphasis, change). Decoration that carries no meaning is
   removed.
6. **The product's own identity.** The product must not look like a
   generic template. Default fonts, default palettes and the stock
   components of a popular kit, used as they come, are what make a product
   look generated. The preset's anti-generic checklist makes this concrete.
7. **The domain's words.** Labels and messages use the terms of the domain
   glossary, in the users' language, with one name for one thing
   everywhere.

## Documents

From Phase 2, the adopted preset adds its design method here as `method.md`,
together with its companion documents (for a visual product: foundations,
components, accessibility, the anti-generic checklist and the component
gates). From Phase 3, the foundations, the components and the writing style
of this product are filled in.

| Document | Holds |
|----------|-------|
| `README.md` | These principles. |
| `method.md` and companions | The preset's method for this medium. Added in Phase 2. |
| `identity.md` | The chosen direction, typefaces, logo and icons, with their reasons and licences. Written in Phase 3. |
| `writing-style.md` | Voice, tone, vocabulary and formats. Written in Phase 3. |
