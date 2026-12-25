# Component Definition of Done

The gate a design-system component passes after it is built, before it is
used in any feature. The Definition of Ready checked decisions on paper;
this list checks the component as it really behaves in a browser, where a
colour can sit on an unexpected background, the tab order can differ from
the plan, and an in-between width can break a layout that looked fine at the
two extremes.

## The list

- [ ] It appears in the live catalog in every declared state, with
      realistic content in the users' language.
- [ ] The real contrast was checked in the browser, not only the palette
      calculation.
- [ ] It works with the keyboard alone, in a logical order, with the focus
      always visible.
- [ ] A screen reader announces it correctly (for a new pattern, tested with
      one screen reader).
- [ ] It was checked at 320 pixels wide, at a tablet width and at a desktop
      width, and at 200% zoom.
- [ ] It was checked with "reduce motion" on.
- [ ] The overflowing case (very long text, very large numbers, many items)
      and the missing-value case behave as declared.
- [ ] It uses only tokens: the token check and the linter pass.
- [ ] It has tests for its own logic, when it has any, and axe finds no
      violation on the catalog page.
- [ ] It passes `docs/design/anti-generic.md`.

## Why both gates

The Definition of Ready guarantees that the component was designed on
purpose; the Definition of Done guarantees that the built component
matches the design in the real conditions of use. Skipping the first means
improvising; skipping the second means trusting a plan that the browser has
not confirmed.
