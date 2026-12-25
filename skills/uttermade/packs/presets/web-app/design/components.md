# Components

This document explains how components are organised, built and named, and
which states each one must declare. Every component lives in
`app/design-system/components/` and appears in the live catalog.

## Levels

Components are organised by growing complexity. Each level is built only
from the levels below it.

| Level | What it is | Examples |
|-------|-----------|----------|
| Tokens | The foundations: named values. | A colour role, a spacing step. |
| Controls | Single interactive or display elements, usually wrapping one React Aria component. | Button, text field, number field, checkbox, select, badge. |
| Composites | Small groups of controls with one purpose. | A search field with its button, a labelled value, a date range. |
| Patterns | Complete, recognisable sections, with their states. | A data table with sorting and its empty state, a form section, a dialog. |
| Layouts | The arrangement of patterns on a page, without content. | The application shell, a list-and-detail layout. |
| Pages | A layout filled with real content. Pages belong to features, not to the design system. | A feature's list page. |

## The mandatory states

Before it is built, every control, composite and pattern declares how it
looks and behaves in each state below, or says explicitly why a state does
not apply. Silence is not allowed.

1. **Default.**
2. **Hovered**, for pointer devices.
3. **Focused from the keyboard**, always visible and distinct from default.
4. **Pressed or active.**
5. **Disabled.**
6. **Invalid or in error**, with the message that explains it.
7. **Empty**: nothing to show yet, with what to do about it.
8. **Loading**, sized like the content it waits for.
9. **Overflowing**: unusually long text, very large numbers, many items.

A component without an empty state is a component that breaks silently the
first day the data is not there.

## How a component is built

- One folder per component, with a kebab-case name like every file in the
  project: `button/button.tsx` exports `Button`, with its test and its
  catalog entry next to it.
- Controls wrap React Aria Components, which provide keyboard support,
  focus management, screen-reader semantics and locale-aware behaviour.
  Never rebuild these by hand.
- Visual variants are declared with `tailwind-variants`, using only token
  utilities. The usual variant names are `variant` (for example `primary`,
  `secondary`, `quiet`), `size` (`sm`, `md`, `lg`) and `tone` (`neutral`,
  `success`, `warning`, `danger`).
- States are styled with the React Aria variants (`hovered`, `pressed`,
  `focus-visible`, `disabled`, `invalid`, `selected`), not with JavaScript.
- Props are typed precisely; a component never accepts a raw class name or
  style that would let a feature escape the system.
- Every component is shown in the catalog in every declared state, with
  realistic content in the users' language, including the overflowing case.

## Using components in features

- Features build their screens only from design-system components.
- When a feature needs something the system does not have, it is added to
  the design system first, through the two component gates, and then used.
- A component is changed in one place and the change is checked in the
  catalog, never patched locally inside a feature.
