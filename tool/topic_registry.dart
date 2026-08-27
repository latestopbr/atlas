/// The full 50-plate registry from docs/TOPICS.md — id, plate number and
/// family for every plate, whether or not it has been authored yet.
///
/// Used by `validate_content.dart` to distinguish a genuinely invalid
/// prerequisite/related/term-link id ("dangling", failure class 2/5) from
/// one that is real but not authored yet — content is written out of plate
/// order on purpose (docs/TOPICS.md "Build order"), so a reference to an
/// unwritten-but-real plate is expected, not an error.
class TopicRegistryEntry {
  const TopicRegistryEntry(this.id, this.plate, this.family);

  final String id;
  final int plate;
  final String family;
}

const List<TopicRegistryEntry> topicRegistry = [
  TopicRegistryEntry('what-is-learning', 1, 'foundations'),
  TopicRegistryEntry('vectors-similarity', 2, 'foundations'),
  TopicRegistryEntry('matrices-transformations', 3, 'foundations'),
  TopicRegistryEntry('probability-sampling', 4, 'foundations'),
  TopicRegistryEntry('loss-functions', 5, 'foundations'),
  TopicRegistryEntry('gradients-chain-rule', 6, 'foundations'),
  TopicRegistryEntry('gradient-descent-optimizers', 7, 'foundations'),
  TopicRegistryEntry('generalization-overfitting', 8, 'foundations'),
  TopicRegistryEntry('bias-variance-scaling', 9, 'foundations'),
  TopicRegistryEntry('entropy-cross-entropy', 10, 'foundations'),
  TopicRegistryEntry('linear-logistic-regression', 11, 'classical'),
  TopicRegistryEntry('trees-boosting', 12, 'classical'),
  TopicRegistryEntry('clustering-unsupervised', 13, 'classical'),
  TopicRegistryEntry('dimensionality-reduction', 14, 'classical'),
  TopicRegistryEntry('evaluation-metrics', 15, 'classical'),
  TopicRegistryEntry('perceptron-mlp', 16, 'neural'),
  TopicRegistryEntry('activation-functions', 17, 'neural'),
  TopicRegistryEntry('backpropagation', 18, 'neural'),
  TopicRegistryEntry('initialization-normalization', 19, 'neural'),
  TopicRegistryEntry('residual-connections-depth', 20, 'neural'),
  TopicRegistryEntry('convolutional-networks', 21, 'neural'),
  TopicRegistryEntry('recurrent-networks-lstm', 22, 'neural'),
  TopicRegistryEntry('embeddings-representations', 23, 'neural'),
  TopicRegistryEntry('tokenization', 24, 'transformers'),
  TopicRegistryEntry('self-attention', 25, 'transformers'),
  TopicRegistryEntry('multi-head-attention', 26, 'transformers'),
  TopicRegistryEntry('positional-encoding', 27, 'transformers'),
  TopicRegistryEntry('transformer-block', 28, 'transformers'),
  TopicRegistryEntry('architecture-families', 29, 'transformers'),
  TopicRegistryEntry('autoregressive-generation-kv-cache', 30, 'transformers'),
  TopicRegistryEntry('sampling-decoding', 31, 'transformers'),
  TopicRegistryEntry('context-window-attention-cost', 32, 'transformers'),
  TopicRegistryEntry('mixture-of-experts', 33, 'transformers'),
  TopicRegistryEntry('state-space-models', 34, 'transformers'),
  TopicRegistryEntry('pretraining-scaling-laws', 35, 'training'),
  TopicRegistryEntry('finetuning-instruction-tuning', 36, 'training'),
  TopicRegistryEntry('peft-lora', 37, 'training'),
  TopicRegistryEntry('rlhf-dpo-preferences', 38, 'training'),
  TopicRegistryEntry('reasoning-test-time-compute', 39, 'training'),
  TopicRegistryEntry('distillation', 40, 'training'),
  TopicRegistryEntry('quantization', 41, 'training'),
  TopicRegistryEntry('prompting-as-conditioning', 42, 'systems'),
  TopicRegistryEntry('vector-search-ann', 43, 'systems'),
  TopicRegistryEntry('rag', 44, 'systems'),
  TopicRegistryEntry('tool-use-function-calling', 45, 'systems'),
  TopicRegistryEntry('mcp', 46, 'systems'),
  TopicRegistryEntry('agents', 47, 'systems'),
  TopicRegistryEntry('inference-serving', 48, 'systems'),
  TopicRegistryEntry('multimodality-diffusion', 49, 'frontier'),
  TopicRegistryEntry('evaluation-hallucination-alignment', 50, 'frontier'),
];

final Set<String> topicRegistryIds = topicRegistry.map((e) => e.id).toSet();

final Map<String, int> topicRegistryPlateById = {
  for (final e in topicRegistry) e.id: e.plate,
};

final Map<String, String> topicRegistryFamilyById = {
  for (final e in topicRegistry) e.id: e.family,
};
