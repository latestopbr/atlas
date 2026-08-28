import 'package:atlas/labs/attention_heatmap/attention_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const query = [
    [1.0, 0.0],
    [0.0, 1.0],
    [1.0, 1.0],
  ];
  const key = query;
  const value = query;

  test('every row of the softmax weights sums to 1', () {
    final result = computeAttention(
      query: query,
      key: key,
      value: value,
      temperature: 1,
    );
    for (final row in result.weights) {
      expect(row.reduce((a, b) => a + b), closeTo(1, 1e-9));
    }
  });

  test('matches the hand-computed worked example from t2.md', () {
    final result = computeAttention(
      query: query,
      key: key,
      value: value,
      temperature: 1,
    );
    expect(result.weights[0], [
      closeTo(0.40111, 1e-4),
      closeTo(0.19778, 1e-4),
      closeTo(0.40111, 1e-4),
    ]);
    expect(result.weights[2], [
      closeTo(0.24826, 1e-4),
      closeTo(0.24826, 1e-4),
      closeTo(0.50349, 1e-4),
    ]);
    expect(result.output[0], [closeTo(0.80222, 1e-4), closeTo(0.59889, 1e-4)]);
    expect(result.output[2], [closeTo(0.75174, 1e-4), closeTo(0.75174, 1e-4)]);
  });

  test('changing the query changes the weights it produces', () {
    final before = computeAttention(
      query: query,
      key: key,
      value: value,
      temperature: 1,
    );
    // [5, -5] scores +5 against key[0]=[1,0], -5 against key[1]=[0,1], and
    // 0 against key[2]=[1,1] (whose components cancel) — chosen so it
    // isolates key[0] instead of tying with key[2], which also has a
    // nonzero first component.
    final editedQuery = [
      [5.0, -5.0],
      query[1],
      query[2],
    ];
    final after = computeAttention(
      query: editedQuery,
      key: key,
      value: value,
      temperature: 1,
    );
    expect(after.weights[0], isNot(before.weights[0]));
    // Row 0's query now points hard at key 0, so weight should dominate.
    expect(after.weights[0][0], greaterThan(0.9));
  });

  test('a higher temperature flattens the distribution toward uniform', () {
    final cool = computeAttention(
      query: query,
      key: key,
      value: value,
      temperature: 1,
    );
    final hot = computeAttention(
      query: query,
      key: key,
      value: value,
      temperature: 20,
    );
    // Row 0's spread (max - min weight) should shrink as temperature rises.
    double spread(List<double> row) =>
        row.reduce((a, b) => a > b ? a : b) -
        row.reduce((a, b) => a < b ? a : b);
    expect(spread(hot.weights[0]), lessThan(spread(cool.weights[0])));
  });

  test("unrelated rows are unaffected by editing a different row's query", () {
    final before = computeAttention(
      query: query,
      key: key,
      value: value,
      temperature: 1,
    );
    final editedQuery = [
      [9.0, -9.0],
      query[1],
      query[2],
    ];
    final after = computeAttention(
      query: editedQuery,
      key: key,
      value: value,
      temperature: 1,
    );
    expect(after.weights[1], before.weights[1]);
    expect(after.weights[2], before.weights[2]);
  });
}
