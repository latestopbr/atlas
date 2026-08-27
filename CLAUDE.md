# CLAUDE.md — how to work in this repo

You are building **Atlas**, an offline Flutter Android app that teaches 50 AI/ML concepts
through illustrated interactive plates. Read `SPEC.md` first. This file is *how* to work;
`SPEC.md` is *what* to build.

---

## The five invariants

Break any of these and the work is wrong even if it compiles.

1. **Never claim a check passed that you did not run.** If Flutter isn't installed in this
   environment, say `not run locally — must pass in CI` and move on. Do not write "tests
   pass" after writing tests you never executed. This is the single most important rule
   in this file.
2. **No stubs in main.** A topic, lab, or screen is merged complete or not merged. There is
   no "placeholder for now". If you run out of budget mid-feature, leave it on a branch
   and say so.
3. **No invented facts and no invented citations.** Every source needs a real title, first
   author, year and identifier. If you cannot recall an identifier with certainty, set
   `id_verified: false` and list it in the PR body for human verification. Guessing an
   arXiv number is a fireable offence.
4. **Design tokens only.** No raw hex, no raw `TextStyle(...)`, no magic spacing numbers
   anywhere in `lib/features/**` or `lib/labs/**`. Everything comes from
   `lib/design/`. The lint rules enforce it; do not weaken the lint rules.
5. **Offline forever.** No `http`, `dio`, `firebase`, analytics, or any package that opens
   a socket. `AndroidManifest.xml` must never gain `android.permission.INTERNET`.

---

## Working rhythm

- **One milestone per session.** `docs/ROADMAP.md` defines them and their exit criteria.
  Do not start M(n+1) work while M(n) has open exit criteria. If you finish early, harden:
  tests, goldens, accessibility.
- **Plan before writing.** For any task over ~100 lines, write the plan first: files you'll
  touch, the contract of each new type, the tests you'll add. Then build.
- **Small commits, conventional messages.** `feat(labs): attention heatmap lab`,
  `content(transformers): plates 24–28`, `fix(map): hit-test at zoom < 0.6`.
- **Every PR body must contain a "Verified / Not verified" split.** Example:
  ```
  Verified by running: flutter analyze (clean), flutter test (142 pass),
                       validate_content.dart (clean)
  Not verified: on-device rendering at WQHD+; S Pen pressure curve
  ```

## When to stop and ask

Stop and ask the human. Do not guess and proceed:

- A `SPEC.md` requirement is ambiguous or contradicts another doc.
- You want to add a dependency not in the approved list below.
- You want to change the design direction, palette, or typefaces.
- A factual claim in content matters and you are not confident — flag it, don't write it.
- The Android build fails for a reason you cannot reproduce locally.
- You are about to write something you'd describe as "good enough for now".

## Approved dependencies

Adding anything outside this list requires asking first.

```
flutter_riverpod + riverpod_annotation   state
go_router                                navigation
drift + sqlite3_flutter_libs             persistence, migrations
freezed + json_serializable              immutable models
flutter_math_fork                        LaTeX in T3
google_fonts  (bundled offline, NOT fetched at runtime — see design doc)
vector_math                              lab maths
collection, equatable                    utilities
very_good_analysis                       lints
mocktail, golden_toolkit                 testing
share_plus, file_picker                  progress export/import only
```

Explicitly **banned**: any HTTP client, any analytics SDK, `webview_flutter`,
`flutter_svg` for plates (plates are `CustomPainter`, not SVG assets), animated
Lottie/Rive files, emoji used as icons.

---

## Repository layout

```
lib/
  app/          bootstrap, router, theme wiring, providers scope
  design/       tokens, primitives, motion, painters/, icons/  ← imports nothing from features
  core/         Result, failures, extensions, clock, logging
  domain/       entities, mastery, fsrs, graph, ability estimation   ← pure Dart, no Flutter
  data/         content bundle loader, drift db, repositories
  features/     map/ plate/ drill/ paths/ index/ progress/ quiz/ onboarding/
  labs/         one folder per lab, each exporting a ConceptLab
content/
  topics/<id>/  topic.yaml  t1.md t2.md t3.md t4.md  checks.yaml  sources.yaml
  paths/        *.yaml
  schema/       *.schema.json
tool/
  validate_content.dart   build_bundle.dart   layout_graph.dart
assets/
  content_bundle.json  fonts/
test/  test/goldens/  integration_test/
```

**Dependency rule, enforced by lint:** `domain` imports nothing. `design` imports only
Flutter + `core`. `features` may import `design`, `domain`, `data`, `core`. `labs` may
import `design`, `core`, `domain`. Nothing imports `features` except `app`.

`lib/domain` must contain **zero Flutter imports**. It is plain Dart so it can be tested
without a widget binding, and so the mastery/FSRS/ability logic is provably deterministic.

---

## Content work

Read `docs/CONTENT_STYLE_GUIDE.md` in full before writing a single topic. Summary of the
rules you will most want to break:

- Four tiers are **four separate texts**. Do not write T2 and then pad it into T3.
- T2 or T3 must contain **one worked numeric example with real numbers you computed**.
  Compute it. Show the arithmetic. Do not write `≈ 0.73` and hope.
- ≥2 misconceptions, each as `claim → why it's tempting → what's true`.
- 3 self-checks phrased as "you understand this if you can …" and each must be falsifiable.
- Every check item with a wrong answer that maps to a misconception must set
  `misconceptionId`. This is what powers targeted remediation; skipping it guts the feature.
- Batch size is **5 topics per PR**. Run `dart run tool/validate_content.dart` before
  opening it. Update `docs/CONTENT_LEDGER.md`.

## Lab work

Read `docs/INTERACTIVES.md`. Every lab:

1. Implements `ConceptLab` and is registered in `lib/labs/registry.dart`.
2. Computes real values — no hardcoded output arrays, no pre-recorded animations.
3. Ships ≥3 presets, one of which demonstrates a failure or degenerate case.
4. Ships a challenge with a machine-checkable success predicate.
5. Ships a `staticFrame()` used when `MediaQuery.disableAnimations` is true.
6. Has a golden test of its initial frame at 1080×2340 and a widget test of its challenge
   predicate going false → true.
7. Runs at 120 Hz: no allocation in `paint()`, no `Path` rebuilt per frame that could be
   cached, `RepaintBoundary` around the canvas.

## Testing expectations

- `domain/` — unit tests, ≥85% lines. FSRS, mastery derivation, ability estimation and
  graph algorithms all get property-style tests (round-trip, monotonicity, no-cycles).
- `design/` — golden tests for every primitive, light and dark, 1.0× and 1.3× text scale.
- `labs/` — golden + challenge-predicate test each.
- `features/` — widget tests for the state machines (quiz flow, drill flow, tier switch).
- `integration_test/` — one smoke test: launch → map → open plate 25 → switch to T3 →
  run the lab challenge → answer a check → see mastery change.

## Performance budget

- Cold start to interactive map: < 1200 ms on S22 Ultra release build.
- Plate open: first frame < 120 ms.
- No frame over 8 ms during lab interaction (120 Hz budget).
- Release APK (arm64) < 40 MB including all content and fonts.
- Content bundle parse is lazy per topic; the map only needs id/title/family/prereqs.

## Android specifics

- Java 17, AGP + Gradle versions pinned in `android/gradle/wrapper` — do not float them.
- `minSdk 26`, `target/compileSdk 35`, Kotlin JVM target 17.
- Release: `isMinifyEnabled = true`, `isShrinkResources = true`, Flutter's default
  ProGuard rules plus rules for drift.
- Enable high refresh rate; do not force 60 Hz.
- Edge-to-edge with proper insets; the plate's corner registration marks must not collide
  with the punch-hole camera or gesture bar.
- Signing: if the `ANDROID_KEYSTORE_BASE64` secret exists, sign with it; otherwise build a
  debug-signed release so the human always gets an installable APK. Never fail the build
  purely for lack of a keystore.

## Communication style in this repo

Short, specific, no hype. Report what you did, what you verified, what you're unsure
about, and what you need. If something in these docs is wrong or is making the app worse,
say so directly and propose the fix — do not silently work around it.
