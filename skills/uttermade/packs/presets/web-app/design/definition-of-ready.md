# Component Definition of Ready

The gate a design-system component passes before it is built. While any
item is missing, the component is not ready, and building it would mean
deciding on the fly what should have been decided on purpose.

## The list

- [ ] **Purpose**: the component's job in one sentence, and the
      first-release screens that need it.
- [ ] **Level**: control, composite, pattern or layout, and the components
      it is made of.
- [ ] **States**: every state in `docs/design/components.md` is described,
      or marked "does not apply" with the reason.
- [ ] **Variants**: the variants and sizes it offers, and when each is
      used. No variant without a screen that needs it.
- [ ] **Tokens**: every colour, size and spacing it uses is an existing
      token. A missing token is added to the foundations first.
- [ ] **Contrast**: every text and background pair, and every boundary, is
      calculated as described in `docs/design/accessibility.md` and meets
      the minimum.
- [ ] **Keyboard and screen readers**: how it is reached and operated with
      the keyboard, and what a screen reader announces. Usually inherited
      from React Aria; written down anyway.
- [ ] **Responsive behaviour**: how it adapts from the narrowest to the
      widest layout.
- [ ] **Content limits**: what happens with very long text, very large
      numbers, missing values and many items.
- [ ] **Text**: its labels and messages, in the users' language, following
      `docs/design/writing-style.md`.

## An example

A "Save" button for forms:

- **Purpose**: submits the form it belongs to; used on every editing page.
- **Level**: control, wrapping React Aria's `Button`.
- **States**: default (`accent` background, `accent-text` label); hovered
  (`accent-hover`); focused (the `focus` ring outside the button); pressed
  (`accent-hover`, slightly inset); disabled (`surface` background,
  `text-disabled` label; contrast is not required for disabled controls,
  but the label stays readable); loading (a spinner replaces the icon, the
  label reads "Saving…", the button ignores new presses); invalid, empty
  and overflowing do not apply to the button itself, because the form shows
  errors and the label is fixed.
- **Variants**: `primary` only; secondary actions use the secondary
  button.
- **Contrast**: `accent-text` on `accent` calculated at 7.2:1, above 4.5:1.
- **Keyboard**: reached with Tab, pressed with Enter or Space; announced as
  "Save, button".
- **Responsive**: full width below `sm`, natural width above.
- **Text**: "Save", and "Saving…" while loading, in the users' language.
