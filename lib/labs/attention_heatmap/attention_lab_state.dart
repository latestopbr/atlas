import 'package:atlas/labs/concept_lab.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'attention_lab_state.freezed.dart';

/// Parameter state for the `attention-heatmap` lab. Immutable: every edit
/// produces a new instance via `copyWith`, which is what makes the lab a
/// pure function of its state and therefore golden-testable
/// (docs/INTERACTIVES.md §1).
@freezed
sealed class AttentionLabState extends LabState with _$AttentionLabState {
  const factory AttentionLabState({
    required List<String> tokens,
    required List<List<double>> baseQuery,
    required List<List<double>> baseKey,
    required List<List<double>> baseValue,
    required Map<int, List<double>> queryOverrides,
    required Map<int, List<double>> keyOverrides,
    required double temperature,
    required int selectedToken,
    required String activePresetId,
  }) = _AttentionLabState;

  const AttentionLabState._();

  int get sequenceLength => tokens.length;
  int get dimension => baseQuery.first.length;

  List<double> effectiveQuery(int i) => queryOverrides[i] ?? baseQuery[i];
  List<double> effectiveKey(int i) => keyOverrides[i] ?? baseKey[i];
}
