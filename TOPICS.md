# The 50 Plates

Plate numbers are stable IDs and never change once assigned. Prerequisites are given by
plate number and must form a DAG (CI enforces). Roots are 01, 02, 04.

The **seed line** column is the intended one-sentence framing. Authors may sharpen the
wording but must not exceed 25 words, must not add hedging, and must not turn it into a
definition-by-restatement ("Tokenization is the process of tokenizing…").

`primary lab` names the required interactive; specs in `docs/INTERACTIVES.md`.

---

## Family: `foundations` — plates 01–10

| # | id | title | prereqs | seed line | primary lab |
|---|---|---|---|---|---|
| 01 | `what-is-learning` | What "learning" actually means | — | Learning is search: pick a family of functions, then use data to choose the member that generalises. | `hypothesis-space` |
| 02 | `vectors-similarity` | Vectors, dot products, similarity | — | A vector is a list of numbers; the dot product turns two of them into one number meaning "how aligned". | `dot-product-dial` |
| 03 | `matrices-transformations` | Matrices as transformations | 02 | A matrix is a function that stretches and rotates space; matrix multiplication is composing those functions. | `matrix-warp` |
| 04 | `probability-sampling` | Distributions and sampling | — | A distribution is a budget of belief spread over outcomes; sampling spends it. | `sampler-bench` |
| 05 | `loss-functions` | Loss: the thing you actually asked for | 01, 04 | The loss is the only thing the model optimises, so it is the only thing you truly asked for. | `loss-surgery` |
| 06 | `gradients-chain-rule` | Gradients and the chain rule | 05 | The gradient points uphill in loss; the chain rule computes it through arbitrarily deep composition. | `chain-rule-tracer` |
| 07 | `gradient-descent-optimizers` | Gradient descent and optimisers | 06 | Step downhill, repeatedly. Optimisers differ only in how they estimate the direction and size of that step. | `descent-arena` |
| 08 | `generalization-overfitting` | Generalisation and overfitting | 01, 05 | A model that memorises its training set has learned the data, not the pattern behind it. | `overfit-slider` |
| 09 | `bias-variance-scaling` | Bias, variance, and scaling behaviour | 08 | Error splits into wrong-shaped model, over-sensitive model, and irreducible noise — and scaling attacks these differently. | `error-decomposer` |
| 10 | `entropy-cross-entropy` | Entropy and cross-entropy | 04, 05 | Entropy is the average surprise of a distribution; cross-entropy measures how surprised your model is by reality. | `surprise-meter` |

## Family: `classical` — plates 11–15

| # | id | title | prereqs | seed line | primary lab |
|---|---|---|---|---|---|
| 11 | `linear-logistic-regression` | Linear and logistic regression | 05, 07 | Fit a line, then squash it into a probability — the smallest complete example of everything that follows. | `two-model-fit` |
| 12 | `trees-boosting` | Trees, forests, gradient boosting | 08 | Ask a sequence of yes/no questions; then train hundreds of small trees, each fixing the last one's mistakes. | `tree-grower` |
| 13 | `clustering-unsupervised` | Clustering and unsupervised learning | 02 | Without labels, structure has to come from distance: things near each other get called the same thing. | `kmeans-table` |
| 14 | `dimensionality-reduction` | PCA, t-SNE, UMAP | 02, 03 | Throw away the directions the data doesn't vary in; keep the ones it does. | `projection-lens` |
| 15 | `evaluation-metrics` | Metrics, thresholds, calibration | 04, 08 | Accuracy hides the errors you care about; precision, recall and calibration expose them. | `threshold-dial` |

## Family: `neural` — plates 16–23

| # | id | title | prereqs | seed line | primary lab |
|---|---|---|---|---|---|
| 16 | `perceptron-mlp` | The perceptron and the MLP | 03, 11 | Stack linear layers with a nonlinearity between them and you can approximate essentially any function. | `mlp-sculptor` |
| 17 | `activation-functions` | Activations and why nonlinearity matters | 16 | Without a nonlinearity, a hundred stacked layers collapse into one. The activation is what buys you depth. | `collapse-demo` |
| 18 | `backpropagation` | Backpropagation, mechanically | 06, 16 | Backprop is the chain rule executed as a graph traversal, reusing every partial result exactly once. | `backprop-stepper` |
| 19 | `initialization-normalization` | Initialisation, BatchNorm, LayerNorm, RMSNorm | 17, 18 | Deep networks fail from bad scale, not bad ideas; init and normalisation keep activations in a workable range. | `activation-histogram` |
| 20 | `residual-connections-depth` | Residual connections and depth | 18, 19 | Give the gradient a shortcut home and depth stops being a liability. | `gradient-highway` |
| 21 | `convolutional-networks` | Convolution and CNNs | 16, 17 | Slide the same small filter everywhere: translation invariance and massive parameter sharing, for free. | `kernel-slider` |
| 22 | `recurrent-networks-lstm` | RNNs, LSTMs, and why sequences were hard | 18 | Process a sequence one step at a time carrying state — powerful, but the gradient must survive the whole trip. | `unroll-viewer` |
| 23 | `embeddings-representations` | Embeddings and learned representations | 02, 16 | Turn discrete things into vectors whose geometry encodes meaning, and similarity becomes arithmetic. | `embedding-atlas` |

## Family: `transformers` — plates 24–34

| # | id | title | prereqs | seed line | primary lab |
|---|---|---|---|---|---|
| 24 | `tokenization` | Tokenisation and vocabularies | 23 | The model never sees text. It sees integers from a merge table that someone else's corpus decided. | `bpe-workbench` |
| 25 | `self-attention` | Self-attention (Q, K, V) | 03, 23 | Every token asks every other token "how much do you matter to me", and mixes them by the answer. | `attention-heatmap` |
| 26 | `multi-head-attention` | Multi-head attention | 25 | Run attention several times in parallel subspaces so different heads can track different relationships. | `head-inspector` |
| 27 | `positional-encoding` | Position: sinusoidal, learned, RoPE, ALiBi | 25 | Attention is order-blind by construction, so position must be injected — and how you inject it decides how far you generalise. | `rope-rotator` |
| 28 | `transformer-block` | The transformer block, end to end | 19, 20, 26, 27 | Attention mixes across tokens, the MLP thinks per token, residual and norm keep it trainable. Repeat N times. | `block-tracer` |
| 29 | `architecture-families` | Decoder-only vs encoder-decoder vs encoder-only | 28 | Whether a model can see the future decides everything it is good for. | `mask-switcher` |
| 30 | `autoregressive-generation-kv-cache` | Autoregressive generation and the KV cache | 24, 29 | Generation is one token at a time; the KV cache is why step 500 isn't 500× slower than step 1. | `kv-cache-viewer` |
| 31 | `sampling-decoding` | Temperature, top-k, top-p, min-p, beam | 04, 10, 30 | The model gives you a distribution, not a word. Decoding is your policy for turning one into the other. | `decoder-console` |
| 32 | `context-window-attention-cost` | Context length and what it costs | 25, 30 | Attention cost grows with the square of length and the KV cache grows linearly — that's the whole long-context problem. | `context-budget` |
| 33 | `mixture-of-experts` | Mixture of Experts | 28 | Route each token to a few of many expert MLPs: far more parameters, roughly the same compute per token. | `router-board` |
| 34 | `state-space-models` | SSMs, Mamba, and attention alternatives | 22, 32 | Recurrence rebuilt to be trainable in parallel — linear in length, constant memory at inference. | `scan-vs-attend` |

## Family: `training` — plates 35–41

| # | id | title | prereqs | seed line | primary lab |
|---|---|---|---|---|---|
| 35 | `pretraining-scaling-laws` | Pretraining, data, and scaling laws | 09, 10, 28 | Predict the next token over enormous text, and capability emerges from a loss that falls on a straight line in log-log. | `compute-allocator` |
| 36 | `finetuning-instruction-tuning` | Fine-tuning and instruction tuning | 35 | Pretraining teaches the language; fine-tuning teaches which of its behaviours you wanted. | `behaviour-shift` |
| 37 | `peft-lora` | LoRA, QLoRA, and parameter-efficient tuning | 03, 36 | Freeze the model and train a low-rank correction — a fraction of a percent of the parameters, most of the benefit. | `rank-budget` |
| 38 | `rlhf-dpo-preferences` | RLHF, reward models, DPO | 04, 36 | Rank two answers instead of writing a perfect one, and use the ranking as the training signal. | `preference-forge` |
| 39 | `reasoning-test-time-compute` | Chain-of-thought, RLVR, test-time compute | 31, 38 | Spend more compute at inference rather than training, and train the model to use that compute well. | `search-budget` |
| 40 | `distillation` | Distillation and model compression | 10, 35 | Train a small model on a big model's whole output distribution, not just its final answer. | `soft-target-lab` |
| 41 | `quantization` | Quantisation: int8, int4, GGUF | 28 | Store weights in fewer bits. What you lose is precision; what you must protect are the outliers. | `bit-crusher` |

## Family: `systems` — plates 42–48

| # | id | title | prereqs | seed line | primary lab |
|---|---|---|---|---|---|
| 42 | `prompting-as-conditioning` | Prompting as conditioning | 30, 36 | A prompt is not an instruction to a system — it is the prefix that conditions a distribution. | `prefix-effect` |
| 43 | `vector-search-ann` | Vector search and ANN indexes | 02, 23 | Exact nearest-neighbour search doesn't scale, so you trade a little recall for orders of magnitude of speed. | `hnsw-explorer` |
| 44 | `rag` | Retrieval-augmented generation | 42, 43 | Retrieve first, then generate — and inherit every weakness of your retriever. | `rag-pipeline` |
| 45 | `tool-use-function-calling` | Tool use and function calling | 42 | The model doesn't call anything. It emits a structured request, and your code decides what happens. | `call-trace` |
| 46 | `mcp` | Model Context Protocol | 45 | One protocol so any model host can talk to any tool server, instead of N×M bespoke integrations. | `mcp-handshake` |
| 47 | `agents` | Agent loops, memory, multi-agent | 39, 45, 46 | A loop: observe, decide, act, repeat — where the hard parts are stopping, remembering, and recovering. | `agent-loop-sim` |
| 48 | `inference-serving` | Serving: batching, paging, speculation | 30, 41 | Throughput and latency are in tension; batching, paging and speculative decoding are how you buy both. | `serving-bench` |

## Family: `frontier` — plates 49–50

| # | id | title | prereqs | seed line | primary lab |
|---|---|---|---|---|---|
| 49 | `multimodality-diffusion` | Vision encoders, VLMs, diffusion | 04, 21, 28 | Project images into the same space as tokens; or generate by learning to reverse noise. | `denoise-stepper` |
| 50 | `evaluation-hallucination-alignment` | Evaluation, hallucination, alignment | 15, 38, 44 | A model trained to be plausible will be confidently wrong; measuring that honestly is most of the work. | `benchmark-autopsy` |

---

## Build order

Do **not** author in plate order. Author in dependency order so that `[[term]]` cross-links
always resolve to an existing plate, and so the earliest merged content is the content
most people read first.

```
Batch 1  01 02 03 04 05     roots + loss
Batch 2  06 07 08 09 10     the optimisation spine
Batch 3  23 24 25 26 27     jump early to the transformer core (highest reader demand)
Batch 4  16 17 18 19 20     neural foundations backfill
Batch 5  28 29 30 31 32     the LLM you actually use
Batch 6  42 43 44 45 46     applied systems incl. MCP
Batch 7  11 12 13 14 15     classical
Batch 8  35 36 37 38 39     training
Batch 9  21 22 33 34 40 41  the remainder of neural/transformer/training
Batch 10 47 48 49 50        agents, serving, frontier
```

Batch 3 is deliberately out of order: it is what makes the app worth opening, and it
proves the cross-linking system under real strain early. Its `[[term]]` references to
un-authored plates must resolve to a "not yet in this atlas" chip, which is the **one**
permitted incomplete state, and it must be gone before the v1.0 tag.
