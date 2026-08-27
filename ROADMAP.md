# Roadmap

One milestone per Claude Code session. A milestone is finished when **every** exit
criterion is true — not when the code "basically works". Do not begin M(n+1) while M(n)
has an open criterion.

---

## M0 — The loop closes

Prove the whole pipeline end to end with one topic, so that every later session is just
filling in a machine that already runs.

**Build:** Flutter project scaffold · design tokens + theme + 6 primitives · CI workflow
producing a downloadable APK · content schema + validator + bundle builder · **one**
complete topic (`25 self-attention`, all four tiers, checks, sources, misconceptions) ·
its lab (`attention-heatmap`) · a minimal Map showing that one plate · the Plate screen.

**Exit criteria**
- [ ] GitHub Actions run is green and produces `app-arm64-v8a-release.apk` as an artifact.
- [ ] That APK installs on the S22 Ultra and opens to the Map.
- [ ] Plate 25 opens, all four tiers render, LaTeX renders in T3.
- [ ] `attention-heatmap` computes real softmax values that change when Q is edited.
- [ ] `validate_content.dart` passes on the single topic and *fails* on a fixture with a
      missing tier, a cycle, and a banned phrase.
- [ ] Golden tests exist for the 6 primitives, light and dark.
- [ ] `AndroidManifest.xml` has no permissions; the grep test asserts it.
- [ ] `flutter analyze` clean.

## M1 — Content machine

**Build:** term chips + bottom sheet · sources rendering · misconception blocks ·
self-checks · worked blocks · Batch 1 (topics 01–05) and Batch 2 (06–10) with their labs ·
`CONTENT_LEDGER.md`.

**Exit criteria**
- [ ] 11 topics complete and passing validation.
- [ ] 11 labs, each with 3 presets, a challenge, and a static frame.
- [ ] Term chips resolve; nesting capped at 2 sheets; reading position preserved.
- [ ] Golden test per lab initial frame.
- [ ] APK still under 40 MB and cold-starts under 1.2 s.

## M2 — Map, mastery, drill

**Build:** full DAG map with pan/zoom/hit-test and committed coordinates · Drift schema +
migrations · attempt log · mastery derivation · FSRS · Drill screen · Progress screen with
calibration report · export/import.

**Exit criteria**
- [ ] Map renders all 50 nodes (placeholder state for unwritten ones) at 120 fps while panning.
- [ ] Mastery is recomputed from the attempt log on launch and matches a golden fixture.
- [ ] FSRS unit tests: determinism, monotonicity, interval growth on repeated `Good`.
- [ ] Drill queue is family-interleaved and never repeats within a session.
- [ ] Calibration report shows confidently-wrong counts and re-queues at 2×.
- [ ] Export → wipe → import restores identical derived state (round-trip test).

## M3 — Placement and paths

**Build:** placement quiz with the pattern-score table and per-family results · self-select
skip path · level override · Paths list and detail with connective tissue · the five
shipped paths.

**Exit criteria**
- [ ] Quiz completes in ≤21 items; results show per-family bars and an override control.
- [ ] Pattern-score monotonicity test passes.
- [ ] Skipping the quiz reaches the same app state as choosing a level.
- [ ] All five paths have a `why` on every step, validated.

## M4 — The other 39 plates

Batches 3–10 from `docs/TOPICS.md`. Five topics per PR, ledger updated each time.

**Exit criteria**
- [ ] 50 topics, 50+ labs, all validation classes clean.
- [ ] Zero `[[term]]` chips pointing at unwritten plates.
- [ ] Every `id_verified: false` either resolved or listed for human verification.
- [ ] Content ledger complete with the open-questions list.

## M5 — Fit and finish

**Build:** onboarding (3 screens, skippable) · Index/glossary with search · settings
(theme, text size, reduced motion, spelling variant) · S Pen margin notes · accessibility
pass · performance pass · the plate-open animation sequence.

**Exit criteria**
- [ ] TalkBack can traverse every screen; all interactive elements labelled.
- [ ] Text scale 1.3× with no clipping on any screen, verified by golden.
- [ ] Reduced-motion path verified for every animation, including the plate open.
- [ ] No frame over 8 ms during lab interaction, measured on device.
- [ ] Cold start < 1.2 s, plate open first frame < 120 ms, APK < 40 MB.
- [ ] S Pen strokes persist per plate and appear in the export.

## M6 — v1.0

**Exit criteria**
- [ ] Release keystore configured; signed APK attached to a `v1.0.0` GitHub Release.
- [ ] Every source `id_verified: true`.
- [ ] Integration smoke test green on CI.
- [ ] `README.md` covers install on Android and the export/import backup story.
- [ ] A written pass over all 50 plates confirming no tier reads as padded.

---

## Later, deliberately not now

Second labs for the five plates listed in `INTERACTIVES.md` §4 · plate print/PDF export ·
a "compare two plates" split view · widget for the daily drill · tablet layout · iOS.
