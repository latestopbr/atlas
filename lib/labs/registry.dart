import 'package:atlas/labs/attention_heatmap/attention_heatmap_lab.dart';
import 'package:atlas/labs/concept_lab.dart';

/// Every lab in the app, keyed by id. `tool/src/validator.dart` reads this
/// file's source text directly (regex over the string-literal keys) to
/// check a topic's declared `labs:` against what's actually registered, so
/// the two stay in sync without a shared package between `tool/` and
/// `lib/`.
final Map<String, ConceptLab Function()> labRegistry = {
  'attention-heatmap': () => const AttentionHeatmapLab(),
};
