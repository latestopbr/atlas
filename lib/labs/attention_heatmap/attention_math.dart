import 'dart:math' as math;

/// The result of one real attention computation — every field is computed
/// fresh on every call, never precomputed or recorded
/// (docs/INTERACTIVES.md §1: "if a lab fakes its numbers, it is a bug").
class AttentionResult {
  const AttentionResult({
    required this.scores,
    required this.weights,
    required this.output,
  });

  /// Raw (pre-softmax) scaled scores, n x n.
  final List<List<double>> scores;

  /// Post-softmax weights, n x n, each row summing to 1.
  final List<List<double>> weights;

  /// weights . V, n x d_v.
  final List<List<double>> output;
}

AttentionResult computeAttention({
  required List<List<double>> query,
  required List<List<double>> key,
  required List<List<double>> value,
  required double temperature,
}) {
  final n = query.length;
  final dK = query.first.length;
  final scale = math.sqrt(dK) * temperature;

  final scores = List.generate(
    n,
    (i) => List.generate(n, (j) => _dot(query[i], key[j]) / scale),
  );

  final weights = List.generate(n, (i) => _softmax(scores[i]));

  final dV = value.first.length;
  final output = List.generate(n, (i) {
    final row = List<double>.filled(dV, 0);
    for (var j = 0; j < n; j++) {
      final w = weights[i][j];
      for (var d = 0; d < dV; d++) {
        row[d] += w * value[j][d];
      }
    }
    return row;
  });

  return AttentionResult(scores: scores, weights: weights, output: output);
}

double _dot(List<double> a, List<double> b) {
  var sum = 0.0;
  for (var i = 0; i < a.length; i++) {
    sum += a[i] * b[i];
  }
  return sum;
}

List<double> _softmax(List<double> values) {
  final maxValue = values.reduce(math.max);
  final exps = values.map((v) => math.exp(v - maxValue)).toList();
  final sum = exps.reduce((a, b) => a + b);
  return exps.map((e) => e / sum).toList();
}
