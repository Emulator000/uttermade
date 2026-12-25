# Foundations

The foundations are the small set of values every screen is made of. Each
one is a named token in `app/design-system/tokens.css`; the values
themselves are chosen in Phase 3 and shown in the live catalog. This
document defines the roles every product needs and the rules the values
follow.

## Colour

Colours are defined in two layers.

1. **Scales**: each hue the direction uses (a neutral, one accent, and the
   status hues) as a scale of steps from lightest to darkest, for example
   `--color-neutral-50` to `--color-neutral-950`.
2. **Roles**: the names components actually use, each pointing to a step of
   a scale. Components use roles, never scale steps directly, so that the
   palette can change without touching a component.

Every product defines at least these roles:

| Role | Used for |
|------|----------|
| `background` | The page behind everything. |
| `surface`, `surface-raised` | Areas and panels on the page; panels above them. |
| `border`, `border-strong` | Separators and outlines; outlines that must stand out. |
| `text`, `text-muted`, `text-disabled` | Main text; secondary text; text of disabled controls. |
| `accent`, `accent-hover`, `accent-text` | The single action colour, its pressed and hovered form, and the text placed on it. |
| `focus` | The keyboard focus ring. |
| `success`, `warning`, `danger`, `info` | Status, each with a matching `-surface` and `-text` role. |

Rules:

- The interface is mostly neutral. The accent marks the main action and the
  current place, and nothing else.
- Status colours always come with a word or an icon: colour alone never
  carries meaning.
- Every text role is checked for contrast against every background role it
  is used on, as `docs/design/accessibility.md` describes.
- A dark theme is built only if a spec asks for it; when it is, it is a
  second mapping of the same roles.

## Typography

- At most two families: one for text and interface, and optionally one for
  display. Both are self-hosted, with their licences recorded in
  `docs/design/identity.md`.
- A type scale of six to eight sizes, named by role (`caption`, `body`,
  `body-strong`, `label`, `heading-3` to `heading-1`, `display`), in `rem`
  so that it follows the reader's own text-size setting.
- Each size has its line height and weight in the token.
- Numbers in tables, totals and any column of figures use tabular numerals
  and are right-aligned, so that digits line up.
- Lines of running text stay between 45 and 80 characters long.

## Spacing

- One spacing scale on a 4-pixel base (4, 8, 12, 16, 24, 32, 48, 64, 96),
  expressed in `rem`.
- Related things sit closer together than unrelated things: spacing shows
  structure.

## Shape

- Two or three radii at most (for example: small for controls, medium for
  panels, full for pills and avatars). Not everything is rounded.
- Borders are one width, with a second width only for emphasis.

## Elevation

- At most three levels: flat (the default), raised (menus, popovers), and
  overlay (dialogs). Most of the interface is flat and separated by space
  and borders, not shadows.

## Motion

- Short durations (100 to 250 milliseconds) and one or two easing curves.
- Motion explains a change (something opened, moved, appeared); it is never
  decorative.
- With the reader's "reduce motion" setting on, movement is replaced by an
  instant change or a fade.

## Layout and density

- Breakpoints, named by role: `sm` for large phones, `md` for tablets,
  `lg` for laptops, `xl` for large screens. Every layout is defined from the
  narrowest width up.
- The density follows the context of use found in discovery: a tool used for
  hours at a desk can be denser than one glanced at on a phone.
- Content has a maximum width; long forms and texts are never stretched
  across a wide screen.
