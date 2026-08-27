# Architecture

Flutter, stable channel, pinned. Offline. No server. One APK.

---

## 1. Layers

```
        app/          bootstrap, router, ProviderScope, theme wiring
          │
    ┌─────┴─────┬──────────────┐
 features/    labs/         design/            ← Flutter
    │            │              │
    └─────┬──────┴──────────────┘
       data/                                   ← Flutter (drift, assets)
          │
       domain/   core/                         ← pure Dart, zero Flutter imports
```

**Enforced by `custom_lint` rules, not by convention:**

- `domain/` imports nothing outside `core/` and dart:*. No `package:flutter`.
- `design/` imports Flutter + `core/` only. Never `features/`, never `domain/`.
- `data/` imports `domain/` + `core/`. Never `features/`, never `design/`.
- `features/` may import anything except another feature's internals (only its barrel).
- `labs/` imports `design/`, `domain/`, `core/`. Never `features/`, never `data/`.
- Only `app/` imports `features/`.

The point of the strict `domain/` rule: mastery, FSRS, ability estimation and graph
algorithms are the parts that must be provably correct, so they are tested as plain Dart
with no widget binding and no async.

## 2. State

**Riverpod** with code generation. Rules:

- One provider per concern; no god-providers.
- All persistent state flows: `Drift → Repository → AsyncNotifier → widget`. Widgets never
  touch drift.
- Lab state is **local** `StateNotifier` scoped to the lab widget — labs are pure and
  disposable, and must not leak into global state.
- No `BuildContext` stored in notifiers. No `ref.read` in `build`.

## 3. Navigation

**go_router**, declarative, with typed routes:

```
/                      map
/plate/:id             plate           ?tier=t1|t2|t3|t4
/plate/:id/checks      checks flow
/drill                 drill
/paths                 paths list
/paths/:id             path detail
/index                 glossary        ?q=
/progress              progress + calibration
/quiz                  placement
/settings              settings
```

Deep-link-shaped even though nothing links in, because it makes the router testable and
makes "resume where you were" trivial (persist the last location string).

## 4. Persistence — Drift

Tables: `topic_reads`, `attempts`, `card_states`, `abilities`, `settings`, `notes`,
`path_progress`. Migrations are numbered from v1 with a test per step
(`schema/drift_schema_vN.json` + `verifySelfIntegrity`). Never drop a column; add and
backfill.

The attempt log is **append-only**. Everything derived (mastery, calibration, ability) is
recomputed from it. This is what makes the model changeable later without data loss and
makes export/import a straight dump.

## 5. Content pipeline

```
content/**            authored YAML + Markdown
   │  tool/validate_content.dart      (schema, DAG, floors, bans, links)
   │  tool/layout_graph.dart          (one-time deterministic map coordinates)
   │  tool/build_bundle.dart          (parse MD → AST, resolve links, minify)
   ▼
assets/content_bundle.json            single asset, gzip-compressed
   │  data/content_repository.dart
   ▼
domain entities
```

- Markdown is parsed **at build time** into a serialised AST. The app never runs a
  Markdown parser at runtime — that's the difference between a 40 ms and a 400 ms plate open.
- The bundle has an index section (id, plate, title, family, line, prereqs, coords) loaded
  eagerly for the Map, and per-topic sections loaded lazily on plate open.
- `tool/layout_graph.dart` runs a force-directed pass **once**, and the coordinates are
  committed. The map is therefore identical on every device and every launch. Re-run it
  only when the DAG changes, and diff the resulting coordinates in review.

## 6. Rendering the plate

`PlateView` composes: `PlateFrame` (registration marks, number, family label) →
`CustomPaint` with the topic's `plate_diagram.painter` → `CalloutLayer` (hit-testing,
44dp expanded targets) → `TierSelector` → `MarkdownAstView` → `SectionBlocks`.

`MarkdownAstView` renders the pre-parsed AST into slivers, so a 900-word T3 with three
LaTeX blocks and an embedded lab scrolls without jank. Lab embeds are `RepaintBoundary`-
wrapped and only build when scrolled within 1.5 viewports.

## 7. Testing

| Layer | Kind | Bar |
|---|---|---|
| `domain/` | unit + property | ≥85% lines; monotonicity and determinism properties |
| `design/` | golden | every primitive × {light, dark} × {1.0×, 1.3×} × {1080×2340, 1440×3088} |
| `labs/` | golden + predicate | initial frame golden; challenge false→true test |
| `features/` | widget | quiz flow, drill flow, tier switch, term-sheet nesting cap |
| content | tool test | `validate_content.dart` has its own tests with fixture failures |
| e2e | integration_test | one smoke path, run on CI emulator |

Goldens live in `test/goldens/` and are reviewed as images in the PR. A golden diff is a
design decision, not a test failure to be blessed away.

## 8. Android

`android/app/build.gradle.kts`:

```
compileSdk 35 · minSdk 26 · targetSdk 35 · Java 17 · Kotlin jvmTarget 17
release { isMinifyEnabled = true; isShrinkResources = true }
ndkVersion pinned
```

- `AndroidManifest.xml` declares **no permissions at all**. A test greps for `INTERNET`.
- Edge-to-edge via `WindowCompat.setDecorFitsSystemWindows(window, false)`; all insets
  handled in Dart. The plate's corner registration marks respect the cutout inset.
- High refresh rate is left to the system — do not call `setFrameRate`, do not force 60.
- Impeller on (default). If a plate shows raster artifacts, fix the path, don't disable
  Impeller.
- Fonts are bundled in `assets/fonts/` and declared in `pubspec.yaml`. `google_fonts` is
  used only for its `TextStyle` definitions with `GoogleFonts.config.allowRuntimeFetching
  = false` — the app must render correctly in airplane mode on first launch.

## 9. CI

`.github/workflows/android-build.yml` — two jobs:

1. **verify** — `flutter analyze`, `flutter test`, `dart run tool/validate_content.dart`,
   permission grep, banned-phrase grep.
2. **build** — needs verify. `flutter build apk --release --target-platform android-arm64`.
   Uploads the APK as an artifact on every run; attaches it to a GitHub Release on a `v*`
   tag, where it also builds a universal APK.

Signing: if the `ANDROID_KEYSTORE_BASE64` secret exists it is decoded and used; otherwise
the build is debug-signed so an installable APK always exists. **The build never fails
purely for lack of a keystore** — the person needs an APK on day one.

Install on the S22 Ultra: download the artifact, open it, allow "Install unknown apps" for
the browser or file manager once. Debug-signed and release-signed builds cannot be
installed over each other — uninstall first when switching.
