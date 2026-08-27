# Content Style Guide

The whole app fails if this document is ignored. The commissioning brief named the exact
problem: AI-written explainers that are "primitive and lying and not made with real use in
mind". Everything here exists to prevent that.

---

## 1. The truth contract

Every factual claim in `content/` must be one of exactly three things:

- **(a) Derived in front of the reader.** The text shows the reasoning or arithmetic.
- **(b) Cited** to an entry in that topic's `sources.yaml`, using `[key]`.
- **(c) Explicitly hedged and bounded** — "typically", "on the order of", "in most
  implementations as of 2026" — and flagged `volatile: true` with an `as_of` date if it
  is the kind of fact that rots.

There is no fourth category. A confident sentence with no derivation, no citation and no
hedge is a defect, even if it happens to be true.

### Citations

- Real title, real first author + "et al.", real year, real identifier.
- **If you cannot recall the identifier with certainty, set `id_verified: false` and list
  it in the PR body.** This is always acceptable. Inventing an arXiv number is never
  acceptable, not even as a "probably right" placeholder.
- Cite the primary source, not a blog post about it. Cite the specific section in `note:`
  when the paper is long.
- Do not cite a paper you are reconstructing from memory of its abstract. Either you know
  what is in it, or you hedge the claim and drop the citation.

### Numbers

- Any number in the text must be reproducible. If you write "roughly 4.2× fewer FLOPs",
  either show the division or cite it.
- Worked examples must be **computed, not gestured at**. Pick numbers small enough to do
  exactly. Show the intermediate values. If a softmax appears, show all the terms.
- Prefer numbers the reader can verify with the lab on the same page. That's the point of
  having the lab there.

### Things that rot

Model sizes, benchmark scores, "state of the art", context-window records, which lab leads
what, pricing, library APIs, and ecosystem specifics. Handle by: (1) preferring mechanism
over leaderboard, (2) using ranges not points, (3) `volatile: true` + `as_of`, (4) writing
so the paragraph stays correct when the number changes.

Never write "the current best model" or "recently released". Write what the technique does.

---

## 2. Tiers are four different texts

The most common failure will be writing T2 and then inflating it into T3. Don't.

**T1 — Field Note (≥250 words, no maths).**
What problem existed before this, what this does about it, and one analogy that is
*load-bearing* — it must explain something, not decorate. State the analogy's breaking
point explicitly, in the same paragraph. Someone who reads only T1 should be able to
follow a conversation about the topic without embarrassing themselves.

**T2 — Anatomy (≥700 words, arithmetic and shapes).**
The mechanism, step by step, with concrete numbers. Tensor shapes at every stage. A
worked example. Pseudo-code where it clarifies. This is the tier most readers live in and
it should be the best-written thing in the app. Do not hand-wave a step because it is
"just linear algebra" — that step is exactly the one they came here for.

**T3 — Measurements (≥900 words, full maths).**
The formal statement. Derivations where they are short and illuminating (derive the
√d_k scaling; don't derive the universal approximation theorem). Complexity in time and
memory, with the constant factors that actually matter. Variants and what they change.
LaTeX is expected. Every symbol is defined at first use, in a symbol list if there are
more than four.

**T4 — In the Wild (≥500 words).**
What breaks in production. What the defaults are and why. What practitioners disagree
about, presented as a real disagreement with both sides' reasoning, not a fake balance.
Cost, latency, memory, debugging. What you would actually check first when it misbehaves.
This tier is where the app earns "made with real use in mind" — write it as though for a
colleague shipping next week.

**Order of writing: T2 first**, then T3, then T1 (easier once you know the mechanism
cold), then T4 last. Writing T1 first produces vague T2s.

---

## 3. Required structural elements

Beyond the tiers, every topic needs:

- **≥2 misconceptions**, each `claim → why it's tempting → what's true`. The "tempting"
  field is not optional filler: it is what makes the correction stick. Write it
  sympathetically — the misconception is usually a reasonable inference from bad diagrams.
- **`not_this`** — one line separating this from its nearest confusable neighbour.
- **3 self-checks** — falsifiable capability statements. "You understand this if you can
  state the shape of every tensor given d_model and n" is good. "You understand attention"
  is not.
- **A worked block** in T2 or T3.
- **Cross-links** via `[[topic-id]]` — aim for 5–15 per topic. Under-linking makes the
  atlas a pile of articles; over-linking makes it unreadable. Link the first occurrence of
  a term, not every occurrence.

---

## 4. Voice

Write like a good textbook author who respects the reader's time, not like a blog.

- Second person for instructions, third person for mechanism. No "we" as in "we can see
  that". No "let's".
- Short sentences. One idea each. Paragraphs of 2–5 sentences.
- Name the thing before explaining it. Don't build suspense.
- Say "this is hard" when it is hard, and say why. False reassurance ("it's actually
  simple!") is a form of lying and makes readers feel stupid when it isn't.
- Admit open problems. If nobody knows why something works, say nobody knows why it works,
  and say what the leading guesses are.
- No jokes, no pop-culture references, no "imagine you're at a party". A field guide has a
  register; keep it.
- British or American spelling — pick one in `docs/CONTENT_LEDGER.md` and never mix.

---

## 5. Banned (CI greps `content/`)

Phrases: `delve`, `in today's fast-paced`, `game-changing`, `revolutionary`,
`the holy grail`, `simply put`, `it's important to note`, `let's dive in`,
`under the hood` *(as a section heading)*, `unleash`, `harness the power`,
`in a nutshell`, `at the end of the day`, `needless to say`, `Think of it like this:`
*(as a sentence opener more than once per topic)`.

Also banned: emoji anywhere; exclamation marks outside quoted code; rhetorical questions
as section headings; "as an AI"; any sentence beginning "Essentially,".

Structural bans: bullet lists longer than 6 items; three consecutive bulleted sections
(prose is the default, lists are the exception); a tier that is more than 30% bullets;
tables wider than 3 columns.

---

## 6. Analogies

Analogies are allowed and encouraged, under three conditions:

1. It explains a **specific mechanism**, not a vibe.
2. Its **breaking point is stated** in the same paragraph.
3. It is not the librarian, the chef, the orchestra, the assembly line, or the
   photocopier. Those five are exhausted. Draw from the topic's own world — signal
   processing, cartography, printing, surveying, logistics, optics, plumbing, accounting.

Example of an acceptable analogy with its breaking point:

> A KV cache is like keeping the working column of a long-hand multiplication instead of
> re-multiplying from the top digit each time you extend the number. The analogy breaks in
> one place that matters: long-hand multiplication's working column is bounded, and the KV
> cache is not — it grows with every token you emit, which is why long conversations run
> out of memory rather than merely getting slow.

---

## 7. Per-topic checklist (paste into the PR)

```
[ ] T1 ≥250w, no maths, one analogy with stated breaking point
[ ] T2 ≥700w, shapes at every stage, worked example computed by hand
[ ] T3 ≥900w, formal statement, complexity, every symbol defined
[ ] T4 ≥500w, failure modes, defaults, a real disagreement
[ ] line ≤25 words and not a restatement of the title
[ ] card60 90–150 words of prose
[ ] ≥2 misconceptions, all three fields each, sympathetic "tempting"
[ ] not_this names a specific confusable neighbour
[ ] 3 falsifiable self-checks
[ ] 6–10 checks, ≤40% select_one, ≥1 lab_challenge, misconception ids wired
[ ] ≥2 sources, id_verified true or flagged in PR body
[ ] lab exists, computes real values, has 3 presets + challenge + static frame
[ ] plate callouts 1..n, anchors resolve
[ ] 5–15 cross-links, first-occurrence only
[ ] validate_content.dart clean
[ ] volatile facts flagged with as_of
```

---

## 8. Batch discipline

Five topics per PR. Never open a second batch while the first is unmerged. After each
batch, update `docs/CONTENT_LEDGER.md` with: topics done, unverified citation count,
open questions for the human, and any term chips still pointing at unwritten plates.
