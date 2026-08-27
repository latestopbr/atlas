# Content Schema

Content is authored as files in `content/`, validated by `tool/validate_content.dart`,
and compiled by `tool/build_bundle.dart` into `assets/content_bundle.json`, which is the
only thing the app reads at runtime. Authoring format and runtime format are deliberately
different: authoring optimises for writing and diffing, runtime for parse speed.

---

## 1. Layout

```
content/
  topics/
    self-attention/
      topic.yaml
      t1.md          Field Note
      t2.md          Anatomy
      t3.md          Measurements
      t4.md          In the Wild
      checks.yaml
      sources.yaml
  paths/
    read-your-own-chatbot.yaml
  terms/
    glossary.yaml          # terms not owned by any single plate
  data/                    # lab datasets
  schema/
    topic.schema.json  checks.schema.json  sources.schema.json  path.schema.json
```

Directory name **is** the topic id. It must be kebab-case and match `topic.yaml:id`.

---

## 2. `topic.yaml`

```yaml
id: self-attention
plate: 25
family: transformers          # foundations|classical|neural|transformers|training|systems|frontier
title: Self-Attention
line: >-
  Every token asks every other token "how much do you matter to me",
  and mixes them by the answer.
card60: >-
  ~120 words. The version you'd give someone walking into a meeting.
  Complete sentences, no bullet points, no hedging.

prerequisites: [matrices-transformations, embeddings-representations]
related: [multi-head-attention, positional-encoding]

labs: [attention-heatmap]

plate_diagram:
  painter: AttentionPlatePainter        # class in lib/design/painters or lib/labs
  callouts:                              # numbered, in mechanism order
    - n: 1
      label: QUERY
      anchor: t2#queries                 # scroll target in the tier body
    - n: 2
      label: KEY
      anchor: t2#keys
    - n: 3
      label: SCORE
      anchor: t2#scores
    - n: 4
      label: MIX
      anchor: t2#weighted-sum

misconceptions:
  - id: attention-is-attention
    claim: Attention means the model is "focusing" the way a person focuses.
    tempting: >-
      The name, and every popular diagram, borrows a cognitive metaphor.
    truth: >-
      It is a weighted average whose weights come from a softmax over dot products.
      There is no observer and no bottleneck; every token is mixed in with some weight,
      including tokens with weight 0.001.
  - id: attention-is-learned-lookup
    claim: The attention weights are learned parameters.
    tempting: >-
      Everything else in the network is a learned weight.
    truth: >-
      The weights are computed at inference from the input. What is learned is the
      three projection matrices that produce Q, K and V.

not_this: >-
  Not the same as the attention in seq2seq encoder-decoder models, where queries come
  from the decoder and keys from the encoder. Self-attention takes all three from the
  same sequence.

self_checks:
  - You can state the shape of every tensor in the operation given d_model and n.
  - You can explain why the scores are divided by the square root of d_k, from the
    variance of a dot product.
  - You can say what changes, and what does not, when the sequence is reversed.

volatile: false
as_of: null                   # required (YYYY-MM) when volatile: true

est_minutes: {t1: 3, t2: 9, t3: 14, t4: 7}
```

### Field rules

| Field | Rule |
|---|---|
| `line` | ≤ 25 words, one sentence, no "is the process of", no hedging |
| `card60` | 90–150 words, prose, no lists |
| `prerequisites` | existing ids; graph must stay acyclic; ≤ 4 entries |
| `labs` | ≥ 1, each registered in `lib/labs/registry.dart` |
| `plate_diagram.callouts` | 3–6, numbered `1..n` contiguously, each anchor must exist |
| `misconceptions` | ≥ 2; every `id` unique app-wide; each needs all three fields |
| `self_checks` | exactly 3, each falsifiable, each beginning with a capability verb |
| `volatile` | if true, `as_of` required and a badge renders in-app |

---

## 3. Tier files `t1.md` … `t4.md`

Extended Markdown. Word floors: **T1 ≥ 250, T2 ≥ 700, T3 ≥ 900, T4 ≥ 500** (excluding
code blocks and LaTeX). CI counts and fails below floor.

Supported syntax beyond CommonMark:

| Syntax | Renders as |
|---|---|
| `[[topic-id]]` or `[[topic-id\|display text]]` | term chip → bottom sheet |
| `$...$` / `$$...$$` | inline / display LaTeX (T3 mostly) |
| `::: lab id="attention-heatmap" :::` | embedded ConceptLab |
| `::: worked` … `:::` | worked-example block, mono figures, tinted inset |
| `::: aside` … `:::` | margin note, `body.small` |
| `::: warn` … `:::` | failure-mode callout, rust rule |
| `{#anchor-id}` after a heading | scroll target for a plate callout |
| ` ```python ` | code block, syntax highlighted, **must be runnable pseudo-code or real** |

Not supported, deliberately: images (plates are painted, not bitmapped), tables wider
than 3 columns (they don't fit a phone), HTML, footnotes, emoji.

**Every topic must contain at least one `::: worked` block in T2 or T3, with real
arithmetic the author computed.**

---

## 4. `checks.yaml`

```yaml
items:
  - id: sa-shape-01
    type: numeric                 # see docs/ASSESSMENT.md §3 for the six types
    tier: t2
    difficulty: 2                 # 1..5
    prompt: >-
      d_model = 512, sequence length 10, single head. How many entries are in the
      attention score matrix before softmax?
    answer: 100
    tolerance: 0
    unit: entries
    explain: >-
      One score per (query, key) pair: n × n = 10 × 10. d_model does not appear.
    misconception: null

  - id: sa-mc-02
    type: select_one
    tier: t1
    difficulty: 2
    prompt: The attention weights for a given input are…
    options:
      - text: computed from the input at inference time
        correct: true
      - text: learned parameters stored in the checkpoint
        misconception: attention-is-learned-lookup
      - text: fixed by the positional encoding
        misconception: null
    explain: >-
      Q, K and V projections are learned; the weights themselves are a softmax over
      dot products of the current input.
```

Rules: **6–10 items per topic**, at least one per tier T1–T3, **≤ 40% may be
`select_one`**, at least one `lab_challenge` type wired to the topic's lab, and every
plausible wrong option that corresponds to a listed misconception **must** set
`misconception:`. Unmapped distractors are allowed only if they are arithmetic slips.

---

## 5. `sources.yaml`

```yaml
sources:
  - key: vaswani2017
    title: Attention Is All You Need
    authors: Vaswani et al.
    year: 2017
    venue: NeurIPS
    identifier: arXiv:1706.03762
    id_verified: true            # false ⇒ CI flags it; must be true before a release tag
    note: Section 3.2.1 is the scaled dot-product definition used here.
```

≥ 2 sources per topic. Prefer the primary paper over a blog explaining the paper. A
source may be cited in text as `[vaswani2017]`, which renders as a superscript marker
linking to the source list at the bottom of the plate.

---

## 6. `paths/*.yaml`

```yaml
id: read-your-own-chatbot
title: Read your own chatbot
blurb: >-
  What actually happens between typing a message and getting a reply, in order.
steps:
  - topic: tokenization
    why: >-
      Everything downstream is measured in tokens, so this is where the units come from.
  - topic: self-attention
    why: >-
      This is the only place information moves between positions.
```

Every step needs a `why` of 15–40 words. A path without connective tissue is just a list
and will be rejected.

---

## 7. Validation (`tool/validate_content.dart`)

Fails the build on any of:

1. Schema violation against `content/schema/*.json`.
2. Prerequisite cycle, dangling id, or a topic unreachable from a root.
3. Missing tier file, or a tier below its word floor.
4. Missing lab, unregistered lab id, or a topic with zero labs.
5. `[[term]]` pointing at a non-existent topic id, outside the Batch 3 exception window.
6. Fewer than 2 misconceptions, or a check whose `misconception` id doesn't exist.
7. Fewer than 6 or more than 10 checks; `select_one` share above 40%; no `lab_challenge`.
8. Fewer than 2 sources, or `id_verified: false` when building a tagged release.
9. `volatile: true` without `as_of`.
10. No `::: worked` block in T2 or T3.
11. Banned phrases (see `docs/CONTENT_STYLE_GUIDE.md` §5) anywhere in `content/`.
12. Any of `TODO`, `TBD`, `lorem`, `placeholder`, `coming soon`, `[insert`.
13. Duplicate plate number, duplicate topic id, duplicate misconception id, duplicate check id.
14. A callout whose `anchor` does not exist in the referenced tier file.

The validator prints a per-topic completeness table and exits non-zero on the first
failure class, listing every instance — not just the first.
