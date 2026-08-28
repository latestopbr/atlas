# Assessment

Three separate systems that share an item bank: **placement** (where do I start),
**checks** (did this plate land), **drill** (do I still know it). Plus **calibration**,
which sits across all three and is the app's most distinctive feature.

All of it is pure Dart in `lib/domain/`. No Flutter imports, fully unit-tested,
deterministic given (state, date).

---

## 1. Reader levels

| Level | Meaning | Default tier | Placement score band |
|---|---|---|---|
| **Newcomer** | Has heard the words | T1 | 0–29 |
| **Applied** | Uses these tools, hasn't opened them | T2 | 30–54 |
| **Builder** | Builds with them, wants the mechanism | T2, T3 one tap away | 55–79 |
| **Researcher** | Reads the papers | T3, with T4 pinned | 80–100 |

**Level is per family, not global.** The seven families from `docs/TOPICS.md` each get
their own score. The app must render "Builder in systems, Newcomer in foundations"
without treating it as an anomaly — it is the single most common real profile.

A global label is shown only as a rounded summary on the Progress screen, computed as the
sample-weighted mean, and it is never used to gate anything.

---

## 2. Placement quiz

**Shape:** ~20 items, 6–8 minutes, adaptive within family, fully skippable.

**Algorithm** — deliberately simple and explainable, not IRT:

```
for each family f:
    ability[f] = 50            // prior
    ask 1 item at difficulty 3
    for k in 1..2:
        if last correct:  next difficulty = min(5, d+1)
        else:             next difficulty = max(1, d-1)
        ask item at that difficulty in family f
    ability[f] = score from the 3-item response pattern (lookup table, 0..100)
```

Three items per family × 7 families = 21 items. The response-pattern → score table is a
committed constant in `lib/domain/placement/pattern_scores.dart` with a test asserting
monotonicity (a strictly better pattern never scores lower).

Simple beats sophisticated here because the output must be **explainable to the user**:
the results screen shows exactly which items produced each family score, and lets the
user override any family level by hand. An estimate you can't argue with is an estimate
people distrust.

**Item selection** avoids items from topics the user has already read, and never repeats
an item within 90 days.

**Results screen** — a seven-bar chart (one per family), the assigned level per family,
the two or three plates recommended as a starting point, and an "adjust these" control.
No score reveal theatrics, no "you're in the top X%", no celebration. It is a
measurement, presented as one.

**Skip path:** a screen listing the four levels with one honest paragraph each and a
"choose for me" link back into the quiz. Nobody is forced through 20 questions to read a
paragraph about tokenisation.

---

## 3. The six item types

`select_one` is capped at 40% of any topic's items because recognising an answer is not
knowing it.

| Type | What it asks | Marking |
|---|---|---|
| `select_one` | Classic multiple choice, 3–4 options | Exact; wrong options carry `misconception` ids |
| `select_many` | "Which of these are true" — partial credit | Jaccard against the correct set, ≥0.75 passes |
| `numeric` | Compute a shape, count, cost, or probability | Within `tolerance`; unit displayed |
| `order` | Drag steps of a mechanism into sequence | Kendall tau vs. correct order, ≥0.85 passes |
| `repair` | A diagram or code snippet with one planted defect; tap the defect | Exact region hit |
| `lab_challenge` | Reach a target state in the topic's lab | The lab's own success predicate |

Every topic must include at least one `lab_challenge`. That is what converts the
interactive from a toy into assessment.

**Every item, every type, asks for confidence first** — a three-way tap
(`Guessing` / `Fairly sure` / `Certain`) shown with the item, before submission. It cannot
be skipped, and it is one tap on the same screen, so it costs about 400 ms.

---

## 4. Calibration

For each attempt, record `(correct, confidence)`. Per family:

```
overconfidence = P(wrong | Certain)  −  P(wrong | Guessing)
```

The **Calibration report** on Progress shows, per family, a 3×2 grid of counts and one
sentence of plain interpretation. The headline number is the count of
**confidently wrong** items — answered `Certain`, scored wrong.

Consequences, not just display:

- Confidently-wrong items re-enter the drill queue at **2× priority** with a shortened
  FSRS interval.
- The remediation shown is the **misconception text**, not the generic explanation —
  which is why wiring `misconception` ids in `checks.yaml` is mandatory.
- If a family has ≥5 confidently-wrong items, the Map annotates that family's cluster
  with a rust-coloured tick and the plate list offers "revisit these four".

Guessed-and-correct is also tracked, and treated as **not yet known**: it does not raise
mastery beyond `seen`, no matter how many times it happens.

---

## 5. Mastery

Per topic, derived — never stored as ground truth:

```
tiersRead        ⊆ {T1,T2,T3,T4}
checkAccuracy    = correct / attempted over that topic's items (last 3 attempts each)
retrievability   = min over that topic's FSRS cards
calibrationBias  = P(wrong | Certain) on that topic
```

```
unseen     no tier read, no attempts
seen       ≥1 tier read
practiced  T2 read AND checkAccuracy ≥ 0.6 AND ≥4 items attempted
mastered   T2+T3 read AND checkAccuracy ≥ 0.85 AND lab challenge passed
             AND calibrationBias ≤ 0.15
rusty      was practiced or mastered AND retrievability < 0.7
```

`mastered` requiring low calibration bias is deliberate: being right while being
confidently wrong elsewhere in the same topic is not mastery.

Because mastery is a pure function of the attempt log and tier-read log, the whole thing
is recomputable, testable with property tests (monotonicity: more correct attempts never
lowers mastery), and survives schema changes.

**Prerequisite readiness** for topic *t* = `min(mastery rank of each prerequisite)`. The
plate shows "2 of 4 prerequisites are still unseen — start with [Plate 03]" as a dismissible
band. It never blocks. Locking content behind a gate is the fastest way to make someone
close an app.

---

## 6. Spaced repetition (Drill)

**FSRS** (four-parameter formulation, default weights, committed as constants) over two
card kinds:

- **Term cards** — from `line` + `card60`. Front: the term. Back: the line, then the card.
- **Check cards** — re-issues of previously-attempted `checks.yaml` items.

Grading maps to FSRS's four grades: `Again / Hard / Good / Easy`, derived from
`(correct, confidence, latency)` rather than asked separately:

```
wrong                              → Again
correct & Guessing                 → Hard
correct & Fairly sure              → Good
correct & Certain & fast (<8s)     → Easy
correct & Certain & slow           → Good
```

Queue rules: 20 items/day cap, family-interleaved (never three consecutive items from one
family — interleaving beats blocking for retention), confidently-wrong items first,
deterministic ordering given (card states, date) so the queue is unit-testable.

Streaks are counted but shown as a small mono number, never as a flame, and breaking one
produces no guilt copy. If the drill is empty, say so and stop — do not manufacture work.

---

## 7. What is deliberately not built

No leaderboards, no XP, no levels-as-points, no badges, no daily notification nagging, no
"you're on fire", no confetti. The reward for learning this material is understanding it,
and dressing that up in slot-machine mechanics would be at odds with the whole premise of
the app.
