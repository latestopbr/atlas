# Design System — "Plate & Specimen"

This document is binding. Every colour, size, weight and duration in the app comes from
here. If a screen needs something not in here, add it here first, with a reason.

---

## 1. The direction

**Atlas is a field atlas of machine intelligence.** Fifty numbered specimen plates, drawn
with the precision of a botanical or anatomical atlas, bound into a taxonomy chart.

This is not decoration — it is load-bearing:

| Field-guide device | What it actually encodes |
|---|---|
| Specimen number (01–50) | Stable topic ID, usable in conversation ("plate 25") |
| Family header | The real taxonomy; also the quiz's ability strands |
| The plate diagram | The concept's mechanism, drawn to scale |
| Numbered callouts ①②③ | The genuine order of operations in the mechanism |
| Corner registration marks | Which of the four depth tiers you have read |
| Fold-out taxonomy chart | The prerequisite DAG |
| Margin notes | Your own S Pen annotations |

Numbering is used because the content really is numbered and really is sequenced. If a
list is not a sequence, it does not get numbers.

**The signature element** is the plate itself: a framed, live, hand-specified diagram with
tappable numbered callouts whose leader lines draw in sequence on open. Everything else in
the app is deliberately quiet so the plate carries the identity.

**The one risk taken:** the app is **light-first**. AI products default to dark; a field
guide is a paper object, and the primary job here is reading long-form text and looking at
line diagrams, both of which are better on paper-toned ground. Dark mode exists and is
good, but the design is authored on paper first.

**Explicitly rejected directions**, because they are what everything else looks like:
warm-cream-plus-high-contrast-serif editorial; near-black with one acid accent;
purple→blue gradient hero with glass cards. If a screen starts drifting toward any of
these, stop and re-read this file.

---

## 2. Colour

Two-spot printing is the mental model: paper, ink, and two spot colours that also give us
a correct **diverging** data ramp for signed values (attention deltas, weights, gradients).
Diverging is the right choice here and viridis/turbo would be wrong — most quantities in
this app have a meaningful zero.

### Light — `paper` (default)

| Token | Hex | Use |
|---|---|---|
| `surface.page` | `#DEE2D9` | app background, cool sage-grey stock |
| `surface.plate` | `#EDEFE9` | plate frame interior, cards |
| `surface.inset` | `#D3D8CE` | wells, code blocks, disabled |
| `rule.hair` | `#B6BDB2` | 1px rules, diagram hairlines |
| `rule.strong` | `#8D958A` | emphasised borders, axis lines |
| `ink.primary` | `#171C1F` | body text, primary strokes |
| `ink.secondary` | `#4A5358` | captions, labels |
| `ink.tertiary` | `#78827F` | disabled, hint |
| `spot.indigo` | `#2F3D8C` | primary action, active state, links, positive pole of ramp |
| `spot.indigo.wash` | `#C9CEE4` | selection fill, chip background |
| `spot.rust` | `#A8442A` | misconceptions, errors, negative pole of ramp |
| `spot.rust.wash` | `#E6CBC1` | error fill |
| `spot.moss` | `#4E6B3E` | correct, mastered, verified |

### Dark — `night plate`

Green-black, not neutral-black and not blue-black. Spot colours lift, never neon.

| Token | Hex |
|---|---|
| `surface.page` | `#141A1C` |
| `surface.plate` | `#1C2325` |
| `surface.inset` | `#101517` |
| `rule.hair` | `#2C3437` |
| `rule.strong` | `#454F52` |
| `ink.primary` | `#DDE2DA` |
| `ink.secondary` | `#9AA49E` |
| `ink.tertiary` | `#6B7570` |
| `spot.indigo` | `#8A97E0` |
| `spot.indigo.wash` | `#232A45` |
| `spot.rust` | `#E0805F` |
| `spot.rust.wash` | `#3A2620` |
| `spot.moss` | `#8FBE72` |

### Data ramp (both modes, values in light mode)

Diverging, indigo → paper → rust:

```
#2F3D8C  #6470B0  #A3ABCE  #DEE2D9  #D0A392  #BC6A4C  #A8442A
  -1.0     -0.66    -0.33     0.0      0.33     0.66     1.0
```

Sequential ramp for unsigned magnitudes (probabilities, attention weights) uses the
indigo half only, `#DEE2D9 → #2F3D8C`. **Never** use rainbow, viridis, turbo, or a
red-green pair (colour-blind hostile — the indigo/rust pair is deliberately safe for
deuteranopia and protanopia).

### Rules

- Body text contrast ≥ 7:1, all other text ≥ 4.5:1, non-text UI ≥ 3:1. Verified by a test.
- Maximum **one** spot colour per diagram, plus the ramp if it's a heatmap.
- Colour never carries meaning alone — pair with fill pattern, shape, or a label.
- No gradients anywhere except the data ramp. No shadows except the modal scrim
  (`#171C1F` at 40%). Elevation is expressed with hairlines and surface steps.

---

## 3. Typography

Three roles, bundled as font files in `assets/fonts/` — never fetched at runtime, because
the app has no network.

| Role | Face | Why |
|---|---|---|
| **Display / labels** | **IBM Plex Sans Condensed** | Specimen-label voice; condensed widths let long technical titles hold one line on a phone |
| **Body / reading** | **Spectral** | Screen-first humanist serif, low contrast, comfortable for the 900-word T3 tiers. Supplies the warmth the Plex family lacks |
| **Data / code / symbols** | **IBM Plex Mono** | Tabular figures for readouts, axis labels, matrix cells, code, specimen numbers |

Plex Condensed and Plex Mono share a designer and skeleton, which holds the system
together; Spectral is the deliberate outsider that makes reading pleasant.

### Scale

| Token | Size / line-height | Face | Notes |
|---|---|---|---|
| `display.plate` | 32 / 36 | Plex Cond SemiBold | topic title |
| `display.section` | 22 / 28 | Plex Cond SemiBold | |
| `label.family` | 11 / 14 | Plex Cond Medium | ALL CAPS, tracking +0.12em |
| `label.micro` | 10 / 12 | Plex Mono Medium | ALL CAPS, tracking +0.10em, callout + axis labels |
| `body.lead` | 18 / 30 | Spectral Regular | the line, 60-second card |
| `body` | 16 / 28 | Spectral Regular | tier text |
| `body.small` | 14 / 24 | Spectral Regular | captions, sources |
| `data` | 14 / 20 | Plex Mono Regular | readouts, tabular figures on |
| `data.small` | 11 / 16 | Plex Mono Regular | matrix cells |
| `code` | 13 / 22 | Plex Mono Regular | code blocks |

- Measure: body text is capped at **68 characters**; on the S22 Ultra this means real
  horizontal padding, not edge-to-edge text.
- Numerals: `FontFeature.tabularFigures()` everywhere a number can change.
- Text scaling must work to **1.3×** with no clipping. Tested.
- Never use italic for emphasis in T3 — it collides with LaTeX variables. Use `ink.primary`
  weight change or a spot-colour underline.

---

## 4. Space, shape, rules

- **Base unit 4.** Allowed spacing: `4, 8, 12, 16, 24, 32, 48, 64`. Nothing else.
- Screen horizontal padding: `20`. Plate frame inset: `16`.
- **Radii: `0` for plate frames and diagram elements, `2` for chips and inputs, `6` for
  sheets and cards. Nothing is a pill.** A plate is a rectangle; that's the point.
- Separation is a **1px `rule.hair` line**, not whitespace-plus-shadow.
- Minimum touch target 48dp; callout hit-targets are expanded to 44dp even though the
  drawn number circle is 20dp.

### Diagram grammar (applies to every plate and every lab canvas)

- Stroke weights: `0.75` hairline/grid, `1.5` primary structure, `2.5` emphasis/active.
- Connections: orthogonal or at 30°/45°/60° only. No arbitrary bezier spaghetti.
- Direction marks are a small barb at 70% along the edge, not an arrowhead at the tip.
- Callout numbers: `12dp` circle, `rule.strong` outline, `label.micro` numeral inside,
  leader line at 45° with a 8dp terminal tick.
- Every axis is labelled with units in `label.micro`. Unlabelled axes fail review.
- Matrices are drawn as real grids with `data.small` cells, never as abstract blobs.

---

## 5. Motion

| Token | ms | Curve | Use |
|---|---|---|---|
| `micro` | 120 | easeOutCubic | taps, toggles, chip states |
| `standard` | 200 | easeOutCubic | sheet, tier switch |
| `enter` | 320 | easeOutCubic | screen push, plate open |
| `sequence` | 40 stagger | linear | callout leader lines |
| `lab` | as needed | — | simulation-driven, not decorative |

**The one orchestrated moment** is the plate open: the frame draws, then callout leader
lines extend in numeric order with a 40 ms stagger, then numbers pop. Total ≤ 520 ms,
interruptible by any touch. There is no second orchestrated moment anywhere in the app.

Every animation needs a `staticFrame` path when `MediaQuery.of(context).disableAnimations`
is true. No exceptions, no crossfade-instead cop-outs — the static frame must be composed
to communicate the same thing.

---

## 6. Icons

A drawn set in `lib/design/icons/`, 24dp grid, `1.5` stroke, square caps, no fills.
Roughly 20 icons total. They are `CustomPainter` paths, not an icon font, so they inherit
stroke weight from the theme and stay consistent with the plates.

Emoji are never used as icons, in content, or in UI copy.

---

## 7. Voice (UI copy)

Field-guide register: precise, unhurried, never chatty, never salesy.

- Buttons name their outcome: `Open plate`, `Check yourself`, `Mark as read`, `Reset lab`.
  Not `Submit`, `Let's go`, `Continue`.
- Empty states give direction: *"No cards due. The drill refills as your reviews come
  round — or open any plate and take its checks."*
- Errors state fact and remedy, in the app's voice, and never apologise:
  *"Progress file didn't import — it's from a newer version of Atlas. Update, then retry."*
- Never: "Simply", "Just", "Easy", "Powerful", "Revolutionary", "✨", "🚀", "Let's dive in",
  "In today's fast-paced world". These fail lint in content and review in UI.
- The app never refers to itself in the first person and never pretends to be a tutor
  persona. It's a book that computes.

---

## 8. Banned patterns (automatic review failure)

1. Purple/blue gradient anything.
2. Glassmorphism / backdrop blur cards.
3. Inter, Roboto, SF, or any system-default face.
4. Uniform 16–24px radii on everything; pill buttons.
5. Drop-shadowed cards floating on a coloured field.
6. Emoji as iconography or section markers.
7. Centred hero + three feature cards.
8. Unrestyled Material widgets shipped as-is (`ElevatedButton`, `Card`, default `AppBar`,
   default `TabBar`, `SnackBar`).
9. Confetti, celebratory bursts, streak flames, badge trophies.
10. Rainbow/viridis/turbo colour ramps.
11. Decorative numbering on non-sequential lists.
12. Raw hex or raw `TextStyle` outside `lib/design/`.

---

## 9. Implementation

```
lib/design/
  tokens/     colors.dart  typography.dart  spacing.dart  motion.dart  shape.dart
  theme/      atlas_theme.dart   (light + dark, exposed via ThemeExtension)
  primitives/ plate_frame.dart  callout.dart  tier_selector.dart  term_chip.dart
              registration_marks.dart  rule.dart  readout.dart  segmented.dart
              misconception_block.dart  source_list.dart  challenge_bar.dart
  painters/   grid.dart  matrix.dart  heatmap.dart  vector_field.dart
              sequence_strip.dart  graph.dart  curve.dart  token_stream.dart
  icons/
```

Tokens are exposed through a `ThemeExtension<AtlasTokens>` so light/dark switch is one
lookup and golden tests can pump both. The eight painters in `painters/` are the entire
drawing vocabulary — a lab that needs a ninth must justify it in its PR.

Every primitive ships with a golden test in light and dark, at 1.0× and 1.3× text scale,
at 1080×2340 and 1440×3088.
