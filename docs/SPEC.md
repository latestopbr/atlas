# Atlas — Specification

> **Atlas** is an offline Android app that teaches the 50 concepts you need to actually
> understand modern AI/ML, through numbered illustrated plates, real interactive
> simulations, an explicit prerequisite map, and four authored depth tiers per topic.

**Status:** pre-implementation spec. This file is the contract. If code and this file
disagree, one of them is a bug — say which, don't silently pick.

---

## 1. What this is, in one paragraph

Most AI-explainer content is a paraphrase of a paraphrase: a definition, an analogy, a
stock diagram, and nothing you could build from. Atlas is the opposite. Every one of the
50 topics ships with a hand-specified diagram ("plate"), a working interactive
simulation you can push on, four separately-authored depth tiers from intuition to
production practice, a declared prerequisite list, a declared misconception list, and
real citations. It is fully offline, has no accounts, no network calls, and no server.

---

## 2. Non-negotiable product principles

These exist because the person commissioning this app named these exact failures.

| # | Principle | What it forbids |
|---|---|---|
| P1 | **Depth over coverage.** A topic ships complete or not at all. | Stubs, "coming soon", one-paragraph topics, filler. |
| P2 | **Every claim is checkable.** Cited, derived in-text, or explicitly hedged. | Invented citations, unsourced numbers, confident guesses. |
| P3 | **Every topic is manipulable.** Reading is the fallback, not the product. | Static screenshots of diagrams; "interactive" that is just a tab bar. |
| P4 | **Structure is content.** Prerequisites, families, tiers and numbering encode real relationships. | Decorative numbering, fake taxonomies, arbitrary ordering. |
| P5 | **Distinct by construction.** The visual identity is specified, not improvised. | Generic Material defaults, template layouts (see `docs/DESIGN_SYSTEM.md`). |
| P6 | **Honest about uncertainty.** Fast-moving facts are dated and flagged in-app. | Stale "state of the art" claims presented as timeless. |
| P7 | **Offline, private, yours.** No network permission in the manifest. | Analytics, telemetry, accounts, ads, cloud sync. |

---

## 3. Target device & platform

- **Primary device:** Samsung Galaxy S22 Ultra. `arm64-v8a`, Android 14/15, 6.8" AMOLED,
  120 Hz adaptive, default resolution 1080×2340 (FHD+) but must survive 1440×3088 (WQHD+).
- **Distribution:** unsigned-for-Play, self-installed APK, built by GitHub Actions on the
  user's own repo and downloaded from the Actions artifact or a GitHub Release.
- `minSdk 26`, `targetSdk 35`, `compileSdk 35`.
- **Release APK targets arm64 only** (`--target-platform android-arm64`) to keep size down.
  A universal APK is built only on tagged releases.
- The app declares **no `INTERNET` permission.** This is a hard requirement and a test.
- **S Pen** is a first-class input, not an afterthought (see §7.7).

**Stack: Flutter (stable channel, pinned version).** Chosen because the product is
50 bespoke animated diagrams: `CustomPainter` + `AnimationController` gives pixel control
at 120 Hz with no WebView bridge, golden-file tests give visual regression protection for
every plate, and a single `flutter build apk` in CI produces the artifact with no cloud
build service. Alternatives were considered and rejected: React Native (weaker custom
2D drawing story, heavier bridge for per-frame simulation), WebView + d3 (jank, breaks
offline-first purity, invites generic web-chrome look), native Compose (fine, but doubles
the cost of the drawing layer for no gain here).

---

## 4. The 50 topics

Full table with IDs, families, prerequisites and one-liners: **`docs/TOPICS.md`**.

Seven **families** (the taxonomy; also the strands the placement quiz measures):

1. `foundations` — what learning is, linear algebra, probability, optimization (10)
2. `classical` — regression, trees, clustering, metrics (5)
3. `neural` — MLPs, backprop, normalization, CNNs, RNNs, embeddings (8)
4. `transformers` — tokenization through MoE and state-space alternatives (11)
5. `training` — pretraining, fine-tuning, PEFT, RLHF/DPO, reasoning, quantization (7)
6. `systems` — prompting, vector search, RAG, tool use, **MCP**, agents, serving (7)
7. `frontier` — multimodality, evaluation, hallucination, safety/alignment (2)

Prerequisites form a **DAG**. CI fails on a cycle, on a dangling prerequisite ID, and on
any topic unreachable from a root. Prerequisites are **advisory, never locked**: the app
warns ("3 of 4 prerequisites unread") and offers a one-tap detour. It never blocks.

---

## 5. Depth tiers — the answer to "beginner / middle / deeper"

Four **authored** tiers per topic. Authored means four genuinely different texts, written
separately. It does **not** mean one text with more words, and it does not mean runtime
summarisation. A tier is not a filter over the same paragraphs.

| Tier | Name | Question it answers | Floor | Math |
|---|---|---|---|---|
| **T1** | **Field Note** | What is it and why does it exist? | ≥250 words | none |
| **T2** | **Anatomy** | How does it actually work, step by step? | ≥700 words | arithmetic + shapes |
| **T3** | **Measurements** | What's the formal statement and cost? | ≥900 words | full, LaTeX |
| **T4** | **In the Wild** | What breaks in production, what do practitioners argue about? | ≥500 words | as needed |

Cutting across all four, every topic also carries:

- **The line** — one sentence, ≤25 words. Shown on the map, in search, on the flashcard.
  This is the "one good sentence" requirement, and it never substitutes for the tiers.
- **The 60-second card** — ~120 words. The "I have to walk into a meeting now" version.
- **Misconceptions** — ≥2, each written as `claim → why it's tempting → what's actually true`.
  These are wired directly into quiz distractors (§8.3).
- **What this is NOT** — one line drawing the boundary against the nearest confusable concept.
- **Self-checks** — 3 falsifiable statements of the form "you understand this if you can…".
- **Sources** — ≥2 primary references with year and identifier.

**Reader levels** (from the placement quiz) set the *default* tier and are never a cap:

| Reader level | Opens at | Map shows |
|---|---|---|
| Newcomer | T1 | Foundations family expanded, rest collapsed |
| Applied | T2 | Full map, systems family highlighted |
| Builder | T2, T3 one tap away | Full map |
| Researcher | T3 | Full map, T4 pinned to top of every topic |

Level is per-family, not global. Being a Builder in `systems` and a Newcomer in
`foundations` is the normal case, and the app must render that without embarrassment.

---

## 6. Information architecture

```
Atlas
├─ Map            The taxonomic chart. Default tab. Pan/zoom DAG of all 50 plates.
├─ Plate          One topic. Signature screen. Diagram + callouts + tiers + lab + checks.
├─ Drill          Today's spaced-repetition queue. 5 minutes, mixed families.
├─ Paths          Curated ordered routes through subsets of the 50.
├─ Index          Alphabetical glossary of every term, symbol and acronym.
└─ Progress       Mastery, calibration report, streaks, export/import.
```

Bottom navigation: Map · Drill · Paths · Index. Progress lives behind the profile mark in
the Map header. Plate is pushed, never a tab.

### 6.1 The Plate screen (the signature)

The plate is a numbered specimen page. Structure, top to bottom:

```
┌─────────────────────────────────────────┐
│ ⌐            PLATE 25                 ¬ │  ← corner registration marks =
│    FAMILY: TRANSFORMERS · 4 PREREQS      │    tiers read (4 marks, fill as read)
│                                          │
│    Self-Attention                        │  display face
│    "Every token asks every other token   │  ← the line
│     how much it matters."                │
│                                          │
│  ┌────────────────────────────────────┐  │
│  │                                    │  │
│  │      THE PLATE — live diagram      │  │  ← CustomPainter, animated,
│  │      with ① ② ③ ④ callouts         │  │    callouts are tappable
│  │                                    │  │
│  └────────────────────────────────────┘  │
│  ① Queries are what each token asks →   │  ← tapping a callout scrolls the
│  ② Keys are what each token offers  →   │    body to the matching anchor
│  ③ …                                     │
│                                          │
│  [ FIELD NOTE ][ ANATOMY ][ MEAS ][ WILD ]│  ← tier selector, segmented
│                                          │
│  … authored body text for the tier …     │
│                                          │
│  ╞══ LAB: attention-heatmap ══════════╡  │  ← embedded ConceptLab, inline
│                                          │
│  … more body …                           │
│                                          │
│  MISCONCEPTIONS · NOT TO BE CONFUSED     │
│  SELF-CHECKS · SOURCES · PREREQUISITES   │
│  [ Check yourself → 6 questions ]        │
│ ⌐                                      ¬ │
└─────────────────────────────────────────┘
```

Any term written `[[key-value-query]]` in the body renders as an inline **term chip**.
Tapping opens a bottom sheet with that term's *line* + 60-second card + a "go to plate"
button. The sheet never destroys reading position. Nesting depth is capped at 2 sheets.

### 6.2 The Map

A force-directed-then-frozen layout of the DAG, drawn as a fold-out taxonomic chart.
Deterministic: positions are computed once at build time by `tool/layout_graph.dart` and
committed, so the map looks identical on every launch and every device. Runtime does
pan/zoom/hit-test only.

Node state is visible without a legend hunt: unseen (hairline outline), seen (filled
outline), practiced (half fill), mastered (full fill + registration tick), rusty
(full fill + hatch). Edge direction is drawn with a small barb, not an arrowhead.

Long-press a node → peek card with the line and prereq status. Tap → plate.

---

## 7. Features

### 7.1 Concept Labs (the interactive layer)

**Every topic has ≥1 lab. This is a build-blocking rule.** Full catalogue with per-topic
assignments: `docs/INTERACTIVES.md`.

All labs implement one contract, `ConceptLab`, and render inside one chrome:

```
controls (sliders/toggles/presets)  →  canvas  →  live readout  →  "notice this" →  challenge
```

- **Real computation, not animation of a recording.** The attention lab multiplies actual
  matrices in Dart. The gradient-descent lab actually descends. The tokenizer lab runs a
  real BPE merge table. If a lab fakes its numbers, it is a bug.
- Every lab exposes **presets** (including at least one "broken" preset that demonstrates
  a failure mode) and a **reset**.
- Every lab has a **challenge**: a target state the learner must reach by manipulating the
  controls ("make head 3 attend to the subject noun"). Completing it counts as a check.
- Every lab has a **reduced-motion static frame** that still communicates the concept.
- Labs are pure functions of their parameter state. No global state, no `DateTime.now()`
  outside an injected clock. This is what makes them golden-testable.

### 7.2 Placement quiz

Adaptive, ~20 items, 6–8 minutes, produces **seven per-family ability scores**, not one
number. Full design in `docs/ASSESSMENT.md`. Skippable — a self-select screen offers the
four reader levels directly, because forcing a quiz on someone who knows their level is
patronising.

### 7.3 Per-topic checks

6–10 items per topic, mixing formats. Multiple-choice is allowed but capped at 40% of
items. See `docs/ASSESSMENT.md` §3 for the six item types (predict-the-output,
order-the-pipeline, repair-the-diagram, numeric-estimate-with-tolerance,
lab-challenge, and select-all).

### 7.4 Confidence calibration

Every check asks for a confidence tap (Guessing / Fairly sure / Certain) *before*
revealing the answer. Progress surfaces a **calibration report**: where you are
confidently wrong, per family. Confidently-wrong items are re-queued at 2× priority
and route to the misconception remediation text, not to the generic explanation.

This is the single most useful thing the app does that a book cannot. Treat it as a
headline feature, not a stat.

### 7.5 Spaced repetition drill

FSRS scheduling over *terms and self-checks*, not whole topics. Daily queue capped at
20 items / ~5 minutes. Queue is deterministic given (card states, date) so it is testable.

### 7.6 Paths

Curated, ordered, hand-written routes. Ship with at least:

- **Read your own chatbot** (12 plates) — tokenizer → attention → sampling → context → RAG → tools
- **From zero** (18 plates) — the foundations spine, in order
- **Ship an LLM feature** (14 plates) — prompting, RAG, evals, serving, cost, MCP, agents
- **Interview prep** (16 plates) — the classics plus the transformer core
- **What changed since 2023** (9 plates) — MoE, RoPE, DPO, RLVR, test-time compute, SSMs

Each path has authored connective tissue between plates ("you need X before Y because…"),
not just a list.

### 7.7 Margin notes (S Pen)

An annotation layer over any plate: S Pen or finger, pressure-sensitive stroke width,
three ink colours from the palette, eraser, per-plate persistence, included in export.
Detect `PointerDeviceKind.stylus`; palm rejection = ignore `touch` pointers while a
stylus pointer is active. Ships in M5; if it slips, it slips — it does not block release.

### 7.8 Progress export / import

A single JSON file via the system share sheet. Contains card states, tier reads, check
history, confidence log, notes. Import merges by max-mastery. This is the entire backup
story and it is sufficient, because there is no account to lose.

### 7.9 Volatility badges

Content items flagged `volatile: true` render with an `AS OF 2026-03` mono tag and a
tap-through: "this moves fast; the mechanism below doesn't." Applies to model sizes,
benchmark numbers, ecosystem specifics, and anything about who leads what.

---

## 8. Data model (domain layer)

```dart
Topic        { id, plateNumber, family, title, line, card60,
               prerequisites: [TopicId], related: [TopicId],
               tiers: {T1..T4}, misconceptions, notThis, selfChecks,
               labs: [LabId], sources, terms, volatile }

Term         { key, title, line, definedIn: TopicId, aliases, symbol? }

CheckItem    { id, topicId, type, prompt, payload, answer,
               family, difficulty 1..5, tier, misconceptionId? }

CardState    { cardId, stability, difficulty, due, lapses, reps, lastGrade }   // FSRS

Attempt      { itemId, correct, confidence, chosenMisconceptionId?, ms, at }

Mastery      { topicId, tiersRead: Set<Tier>, checkAccuracy, calibrationBias,
               retrievability, state: unseen|seen|practiced|mastered|rusty }

Ability      { family, score 0..100, sampleCount, updatedAt }
```

`Mastery.state` is derived, never stored as truth — it is a pure function of tier reads,
attempts and FSRS retrievability, so it can be recomputed from the log at any time.

---

## 9. Quality bar (definition of done)

A change is done when **all** of these are true. Not "mostly".

1. `flutter analyze` — zero issues, zero suppressions added without a comment saying why.
2. `flutter test` — passes; domain layer (`lib/domain`) ≥ 85% line coverage.
3. `dart run tool/validate_content.dart` — passes (schema, DAG, floors, sources, banned phrases).
4. Golden tests pass for any touched design primitive, plate, or lab initial frame.
5. New animation ⇒ a reduced-motion path exists and is tested.
6. New screen ⇒ semantic labels, ≥48dp targets, text scales to 1.3× without clipping or overflow.
7. No `TODO`, `FIXME`, `lorem`, `placeholder`, `coming soon` in `lib/` or `content/`. CI greps.
8. `AndroidManifest.xml` still declares no `INTERNET` permission. CI greps.
9. The PR description states what was **verified by running** vs. what was only reasoned about.

---

## 10. Out of scope (say no to these)

Accounts · cloud sync · social/leaderboards · user-generated topics · an in-app LLM ·
push notifications · iOS (until Android is finished) · a web build · monetisation ·
video · text-to-speech · translations (v1 is English-only, but no hardcoded strings —
everything goes through `l10n` from day one so this stays cheap later).

---

## 11. Risks, named

| Risk | Mitigation |
|---|---|
| **Content volume.** 50 topics × 4 tiers ≈ 120k words. This is the project. | Batch 5 topics per PR, each fully validated. Never open a second batch with the first unmerged. Track in `docs/CONTENT_LEDGER.md`. |
| **Hallucinated citations.** The failure mode that would destroy trust. | `sources.yaml` per topic; `id_verified` flag; CI flags unverified; human/web verification pass before any release tag. |
| **Labs become 50 snowflakes.** | One `ConceptLab` contract + 8 reusable canvas primitives (grid, matrix, vector field, sequence strip, heatmap, graph, curve, token stream). A lab that needs a 9th primitive must justify it. |
| **Visual drift toward generic.** | `docs/DESIGN_SYSTEM.md` tokens are the only source of colour/type/spacing. Raw hex or raw `TextStyle` in a feature file fails lint. |
| **Silent scope creep in Claude Code sessions.** | Milestone exit criteria in `docs/ROADMAP.md`; one milestone per session; CLAUDE.md forbids starting M(n+1) work during M(n). |
