# Anti-generic checklist

Many interfaces produced quickly, by people or by AI, share the same
recognisable look: the default font, a purple gradient, a grid of rounded
cards with soft shadows, an emoji next to every heading, cheerful filler
text. That look tells the user that nobody really designed the product for
them. This checklist is run on the live catalog at the end of Phase 3, and
on every pull request that changes something visible.

The test behind every item: **could this screenshot belong to any product
at all?** If so, it is not done.

## Typography

- [ ] The typefaces were chosen for this product in Phase 3, with a reason
      recorded in `docs/design/identity.md`. A popular default used only
      because it is the default does not count.
- [ ] Hierarchy comes from size, weight and spacing, not from colour or
      boxes.
- [ ] Figures in tables and totals use tabular numerals and line up.

## Colour

- [ ] The interface is mostly neutral, with one accent used for meaning.
- [ ] No decorative gradients, no gradient text, no glow, no neon.
- [ ] No translucent "glass" panels with blurred backgrounds.
- [ ] Status colours always come with a word or an icon.

## Layout and shape

- [ ] Not everything is a card. Structure comes from alignment, spacing and
      dividers; a card is used only for something that is really a
      separate object.
- [ ] Radii are restrained and consistent; not everything is pill-shaped.
- [ ] Shadows are rare and follow the elevation levels.
- [ ] The density fits the context of use: a professional tool used every
      day shows real information, not a few large tiles.
- [ ] Alignment follows a grid; nothing is centred by default when it
      should be aligned.

## Content and voice

- [ ] All content is realistic and in the users' language: no placeholder
      text, no "John Doe", no lorem ipsum.
- [ ] No filler greetings, no exclamation marks in system messages, no
      marketing tone inside the tool.
- [ ] Labels and messages use the words of the domain glossary.
- [ ] Empty states say what is missing and what to do, in one or two
      sentences, without a cartoon.

## Icons and imagery

- [ ] One icon family, one size scale, one stroke weight.
- [ ] No emoji used as icons or as decoration.
- [ ] No sparkle or magic-wand symbols, no generic 3D illustrations, no
      decorative blobs.
- [ ] An icon without a label is used only where its meaning is universal,
      and always has an accessible name.

## Motion

- [ ] Motion is short and explains a change; nothing bounces or slides in
      just to be noticed.
- [ ] Everything works with "reduce motion" on.

## Consistency

- [ ] Every value comes from a token; no one-off colour, size or spacing.
- [ ] The same thing has the same name, look and position everywhere.
- [ ] Every component in the catalog shows its empty, loading, error and
      overflowing states.
