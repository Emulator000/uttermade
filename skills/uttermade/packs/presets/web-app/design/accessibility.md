# Accessibility

The product meets the Web Content Accessibility Guidelines (WCAG) 2.2 at
level AA. Accessibility is part of every component from the start, not a
pass at the end: React Aria Components provide most of the behaviour, and
the rules below cover the rest.

## Requirements

### Seeing

- **Text contrast**: at least 4.5:1 for normal text, and 3:1 for large text
  (24 pixels, or 18.66 pixels bold, and above).
- **Non-text contrast**: at least 3:1 for the visible boundaries of
  controls, for icons that carry meaning, and for the focus indicator,
  against the colours next to them.
- **Colour is never the only signal**: errors, statuses and selections also
  use text, an icon or a shape.
- **Zoom and reflow**: the product stays usable at 200% zoom, and at a width
  of 320 CSS pixels without scrolling sideways (except for data tables,
  which may scroll inside their own area).
- **Text spacing**: nothing breaks when the reader increases line, word and
  letter spacing.

### Operating

- **Keyboard**: everything works with the keyboard alone, in a logical
  order, with no trap.
- **Visible focus**: the keyboard focus is always visible, with the `focus`
  token, and is never hidden behind sticky headers or other elements.
- **Target size**: every pointer target is at least 24 by 24 CSS pixels,
  and at least 44 by 44 for the main controls of screens used on touch
  devices.
- **Motion**: with "reduce motion" on, movement is replaced by an instant
  change or a fade. Nothing flashes.
- **Time**: nothing expires without warning, and unsaved work is not lost
  when a session ends.

### Understanding

- **Language**: the page's `lang` attribute matches the users' language.
- **Labels**: every field has a visible label; placeholders are never used
  as labels.
- **Errors**: an error says what is wrong and how to fix it, next to the
  field, and is announced to screen readers.
- **Consistency**: the same function has the same name and position on
  every page.
- **Redundant entry**: information already given in the same process is
  not asked for again.

### Assistive technologies

- Every control has an accessible name; icons without text have one too,
  and purely decorative icons are hidden from screen readers.
- Status messages (saved, error, loading finished) are announced without
  moving the focus.
- Native elements and React Aria components are preferred to custom ARIA.

## How contrast is checked

The contrast ratio between two colours is
`(L1 + 0.05) / (L2 + 0.05)`, where `L1` is the relative luminance of the
lighter colour and `L2` that of the darker one. Relative luminance is
`0.2126 R + 0.7152 G + 0.0722 B`, where each channel is first converted from
its 0 to 255 value: divide by 255, then, when the result is 0.04045 or
less, divide by 12.92, otherwise compute `((value + 0.055) / 1.055)` raised
to the power 2.4.

For example, a dark grey `#3D3D3D` on white: the grey's channels are 61 of
255, which converts to 0.0467, so its luminance is 0.0467; white's is 1. The
ratio is `1.05 / 0.0967`, about 10.9:1, comfortably above 4.5:1.

In Phase 3, every text role is checked against every background role it is
used on, and the results are listed in the catalog.

## How it is verified

- **Automatically**: every end-to-end test runs axe on each page it visits,
  and fails on any violation.
- **By hand, for every new component and every new page**: a full pass with
  the keyboard alone, a check at 200% zoom and at 320 pixels wide, and a
  check with "reduce motion" on.
- **With a screen reader, for each new pattern**: VoiceOver on macOS,
  Narrator or NVDA on Windows, Orca on Linux.
