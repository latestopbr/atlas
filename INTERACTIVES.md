# Concept Labs

Every plate has at least one lab. A lab is a **real simulation**: it computes its numbers
in Dart, every frame, from the current parameter state. Pre-recorded animations, hardcoded
output arrays, and "interactive" tab-switching are not labs and will be rejected in review.

---

## 1. The contract

```dart
abstract class ConceptLab {
  String get id;
  String get title;
  String get whatToNotice;                 // one sentence, shown under the canvas
  List<LabPreset> get presets;             // >= 3, one demonstrating failure
  LabChallenge get challenge;              // machine-checkable success predicate
  Widget controls(BuildContext, LabState, void Function(LabState));
  void paint(Canvas, Size, LabState, AtlasTokens);
  List<Readout> readouts(LabState);        // live numeric values, Plex Mono
  void paintStaticFrame(Canvas, Size, AtlasTokens);   // reduced-motion
}
```

- `LabState` is immutable (`freezed`). The whole lab is a pure function of it.
- No `DateTime.now()`; time comes from an injected `Clock` so goldens are deterministic.
- No allocation inside `paint()`. Cache `Path`s and `Paint`s. `RepaintBoundary` around the canvas.
- Register in `lib/labs/registry.dart`; embed in content with `::: lab id="attention-heatmap" :::`.

**Chrome (identical for all 50):** controls → canvas in a plate frame → live readouts →
`whatToNotice` → challenge bar. The uniformity is the point: learn the interface once,
use it fifty times.

## 2. Drawing vocabulary

Labs compose from the eight painters in `lib/design/painters/`:
`grid`, `matrix`, `heatmap`, `vector_field`, `sequence_strip`, `graph`, `curve`,
`token_stream`. A lab needing a ninth primitive must justify it in its PR.

---

## 3. The fifty labs

Format: **`id`** — what you manipulate → what you see. *Challenge.*

### foundations

1. **`hypothesis-space`** — pick a model family (line / poly-3 / poly-9 / step) and drag data points → the fitted curve and its train vs. held-out error, updated live. *Find a dataset where poly-9 beats poly-3 on training but loses on held-out.*
2. **`dot-product-dial`** — rotate two vectors on a circle → the dot product, cosine, and projection shadow drawn to scale. *Make the dot product negative while keeping both vectors in the upper half-plane.*
3. **`matrix-warp`** — edit the four cells of a 2×2 → the unit square, unit circle, and a letter glyph deform in real time; determinant and eigenvectors drawn. *Build a matrix that collapses the plane onto a line, and say what its determinant must be.*
4. **`sampler-bench`** — shape a discrete distribution by dragging bars → draw 1/10/1000 samples and watch the empirical histogram converge. *Get the empirical mean within 0.05 of the true mean using ≤50 samples.*
5. **`loss-surgery`** — one dataset, switch between MSE / MAE / Huber / cross-entropy → the fitted model jumps as the loss changes; an outlier is draggable. *Drag one outlier so MSE and MAE fits differ by more than 2 units.*
6. **`chain-rule-tracer`** — build a small computation graph → forward values flow up, local derivatives annotate each edge, the product along a path is highlighted. *Find the path contributing most to df/dx.*
7. **`descent-arena`** — choose a loss surface (bowl / ravine / saddle / two-minima), set learning rate and momentum, pick SGD / Momentum / RMSProp / Adam → the trajectory draws step by step. *Escape the saddle in under 40 steps; then make SGD diverge.*
8. **`overfit-slider`** — model capacity and training-set size sliders → train/val curves diverge live, plus the fitted function. *Find the capacity where val error is minimised, then double the data and find it again.*
9. **`error-decomposer`** — resample the training set repeatedly → see the spread of fitted models, with bias², variance and noise stacked as a live bar. *Change one setting so variance halves and bias rises.*
10. **`surprise-meter`** — set a predicted distribution against a true one → per-outcome surprise in bits, total cross-entropy, and the KL gap shown as area. *Make cross-entropy exactly equal entropy, and explain what you did.*

### classical

11. **`two-model-fit`** — same points, linear vs. logistic → the line, the sigmoid, the decision boundary and the loss for each. *Find data where linear regression gives a "probability" above 1.*
12. **`tree-grower`** — split a 2D dataset by hand or let it choose greedily; add boosting rounds → decision regions redraw, residuals shown per round. *Fit XOR with depth-1 stumps using boosting; note how many rounds it takes.*
13. **`kmeans-table`** — place centroids, step the algorithm → assignment and update phases animate separately; inertia plotted. *Find an initialisation that converges to a visibly wrong clustering.*
14. **`projection-lens`** — a 3D point cloud you can rotate → PCA axes drawn in place, plus the 2D projection; toggle to a t-SNE-style neighbour-preserving layout. *Find a rotation where PC1 explains under 40% of variance.*
15. **`threshold-dial`** — drag the decision threshold → confusion matrix, precision, recall, F1, and the point moving along the ROC and PR curves simultaneously. *Reach recall ≥ 0.9 and report what precision cost you.*

### neural

16. **`mlp-sculptor`** — add/remove hidden units, drag weights → the learned function and each unit's contribution drawn as stacked hinges. *Build a bump function with exactly 4 ReLU units.*
17. **`collapse-demo`** — toggle the activation between identity, ReLU, tanh, GELU across a 5-layer net → with identity, watch the whole stack collapse to one line. *Show that two identity layers are one matrix, by matching the composed matrix by hand.*
18. **`backprop-stepper`** — step forward then backward through a small net → each node lights with its value, then its gradient, with the arithmetic shown per edge. *Predict one weight's gradient before revealing it; be within 10%.*
19. **`activation-histogram`** — choose init scheme and normalisation → per-layer activation histograms across 12 layers, live, with saturation flagged. *Make layer 12's activations collapse to near-zero, then fix it with one change.*
20. **`gradient-highway`** — toggle residual connections on/off, set depth → gradient magnitude per layer drawn as a decaying bar chart. *Get usable gradient at layer 40 with and without residuals; compare.*
21. **`kernel-slider`** — edit a 3×3 kernel, set stride/padding/dilation → the filter slides over a real image patch, output map builds cell by cell, with the arithmetic for the current cell shown. *Build an edge detector, then a blur, from the same nine cells.*
22. **`unroll-viewer`** — sequence length slider, vanilla RNN vs. LSTM → the unrolled graph with gradient magnitude colouring each timestep, gate values shown for LSTM. *Find the length where vanilla RNN gradient falls below 1e-6.*
23. **`embedding-atlas`** — a real small embedding set, 2D-projected → drag to explore, pin words, draw the analogy parallelogram, cosine readouts. *Find a pair whose analogy visibly fails, and say why.*

### transformers

24. **`bpe-workbench`** — type any string, step through a real merge table → tokens split and merge one rule at a time, IDs and boundaries shown, with byte fallback visible. *Find a word that costs 5+ tokens, then a rare word that costs 1.*
25. **`attention-heatmap`** — a short real sentence, editable Q/K/V projections, temperature on the softmax → the full n×n attention matrix as a diverging heatmap plus per-token mixing weights. *Make token 4 attend almost entirely to token 1 by editing the query.*
26. **`head-inspector`** — 4 heads over the same sentence, toggle each → each head's pattern side by side, plus the concatenated output; disable heads to see the output change. *Find the head that tracks adjacency and the one that tracks the subject.*
27. **`rope-rotator`** — position index and frequency band sliders → query/key vectors rotating on the unit circle per band, and the resulting relative-position bias curve; compare sinusoidal / learned / RoPE / ALiBi side by side. *Show why RoPE's score depends only on the difference of positions.*
28. **`block-tracer`** — one token's vector traced through a full block → shape and norm at every stage, with pre-norm vs. post-norm toggled. *Point to the exact stage where information from other tokens first enters.*
29. **`mask-switcher`** — toggle the attention mask between full, causal, and prefix → the mask overlays the heatmap and the model's allowed information flow redraws. *Explain, using the mask, why an encoder can't generate left-to-right without cheating.*
30. **`kv-cache-viewer`** — generate tokens step by step, cache on/off → the cache grows as a visible strip, with FLOPs and memory per step plotted for both modes. *Find the step count where cached generation is 10× cheaper.*
31. **`decoder-console`** — a real next-token distribution; temperature, top-k, top-p, min-p, repetition penalty → the distribution reshapes live, showing exactly which tokens got cut and renormalised. *Produce a setting where top-p 0.9 and top-k 40 select different token sets.*
32. **`context-budget`** — sequence length, layers, heads, dim, batch → attention FLOPs and KV-cache bytes computed live, with the quadratic and linear terms drawn separately. *Find the length where KV cache exceeds 8 GB for a given config.*
33. **`router-board`** — tokens routed to 8 experts, top-k and load-balancing coefficient sliders → routing lines animate, per-expert load bars show collapse or balance. *Induce expert collapse, then fix it with the balancing term.*
34. **`scan-vs-attend`** — same sequence through attention and through a selective scan → cost and memory curves as length grows, with what each mechanism can "see". *Find the length where the scan is 100× cheaper, and a task where attention still wins.*

### training

35. **`compute-allocator`** — a fixed compute budget split between parameters and tokens → predicted loss from a scaling-law curve, with the optimal split marked. *Find the allocation that beats a 10× larger model trained on 10× less data.*
36. **`behaviour-shift`** — a base model's raw continuation vs. the same prompt after instruction tuning → output distributions shown side by side over a small controlled example. *Identify what tuning changed: the knowledge, or the format?*
37. **`rank-budget`** — LoRA rank, target modules, alpha → trainable parameter count, memory, and the low-rank approximation error of a real weight update, drawn as a spectrum. *Match 90% of full-tuning quality with under 1% of parameters.*
38. **`preference-forge`** — rank pairs of outputs by hand → the reward model's scores update, and the resulting policy shift is drawn; toggle between RLHF and DPO objectives. *Create a preference set that produces obvious reward hacking.*
39. **`search-budget`** — samples per problem, verifier accuracy, chain length → accuracy vs. compute curve, with the point where more sampling stops paying. *Find where a weak verifier makes extra sampling actively harmful.*
40. **`soft-target-lab`** — teacher temperature and loss mixing → the teacher's soft distribution vs. the hard label, and what the student learns from each. *Show a case where the soft targets carry information the hard label cannot.*
41. **`bit-crusher`** — bit width, per-tensor vs. per-channel scaling, outlier handling → a real weight matrix quantised live, with error heatmap and the outlier that ruins it. *Get int4 error below the int8 baseline using only outlier handling.*

### systems

42. **`prefix-effect`** — edit a system prefix and few-shot examples → the next-token distribution over a controlled continuation shifts visibly, with a diff of what changed. *Change only the prefix and flip the top token.*
43. **`hnsw-explorer`** — build a small HNSW graph, set M and efSearch → the layered graph draws, and a query's traversal path animates hop by hop; recall vs. hops plotted. *Find settings with recall over 0.95 and fewer than 20 hops.*
44. **`rag-pipeline`** — chunk size, overlap, top-k, reranking on/off → over a real small corpus, retrieved chunks are highlighted and the assembled context window is drawn to scale. *Construct a query where the correct answer exists in the corpus but retrieval misses it.*
45. **`call-trace`** — a tool schema you can edit → the model's emitted call object, the validation step, the execution, and the result fed back — as a labelled sequence diagram. *Break the schema so the call validates but does the wrong thing.*
46. **`mcp-handshake`** — step through an MCP session: initialize → capability negotiation → `tools/list` → `tools/call` → result → the actual JSON-RPC messages, with a client/server/host lane diagram and the trust boundary drawn. Toggle resources, prompts and sampling to see what each adds. *Identify which messages cross the trust boundary, and what a malicious server could do at each.*
47. **`agent-loop-sim`** — a small environment with tools; set max steps, memory size, and stopping rule → the loop runs visibly, with a state trace, and failure modes (looping, thrashing, premature stop) reproducible. *Produce an infinite loop, then fix it with a single change to the stopping rule.*
48. **`serving-bench`** — batch size, sequence length, speculation depth, quantisation → throughput, p50/p99 latency, and memory, with the roofline drawn. *Double throughput while keeping p99 latency under its starting value.*

### frontier

49. **`denoise-stepper`** — noise schedule and step count → an image degrades to noise and is reconstructed step by step, with the predicted noise shown alongside; toggle to a vision-encoder view showing patches becoming tokens. *Find the step count below which the reconstruction visibly fails.*
50. **`benchmark-autopsy`** — a small benchmark with planted flaws (contamination, ambiguous items, a shortcut feature) → two models' scores, and what changes when you remove each flaw. *Make the worse model win by exploiting one flaw only.*

---

## 4. Secondary labs

Some plates warrant a second, smaller lab. These are optional in v1 and tracked as
enhancements, not gaps: `25` (softmax temperature isolated), `31` (beam vs. greedy tree),
`41` (activation vs. weight quantisation split), `44` (chunk-boundary failure gallery),
`46` (transport comparison: stdio vs. HTTP).

## 5. Data used by labs

All lab data ships in the bundle: a ~4k-word corpus for RAG, a 2k-token BPE merge table,
a 300-word embedding set with pre-computed 2D coordinates, six small weight matrices, and
a handful of images at 64×64. Total under 6 MB. No lab may require a download, and no lab
may require more than ~50 ms of computation per frame on the target device — if the honest
computation is too heavy, reduce the problem size rather than faking the result.
