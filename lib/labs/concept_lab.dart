import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/widgets.dart';

/// Marker base for a lab's immutable parameter state. Each lab defines its
/// own concrete (freezed) subtype; [ConceptLab] itself stays non-generic
/// so `lib/labs/registry.dart` can hold every lab in one
/// `Map<String, ConceptLab Function()>` (docs/INTERACTIVES.md §1).
abstract class LabState {
  const LabState();
}

/// One named starting configuration. Every lab ships >= 3, and at least
/// one must demonstrate a failure or degenerate case
/// (docs/INTERACTIVES.md §1).
class LabPreset {
  const LabPreset({required this.id, required this.label, required this.build});

  final String id;
  final String label;
  final LabState Function() build;
}

/// A target state the learner reaches by manipulating the controls, with a
/// machine-checkable success predicate.
class LabChallenge {
  const LabChallenge({
    required this.description,
    required this.isSatisfied,
  });

  final String description;
  final bool Function(LabState state) isSatisfied;
}

/// One live numeric value shown in the lab chrome. Distinct from the
/// `lib/design/primitives/readout.dart` widget that renders it — this is
/// the data a lab computes; the widget is how it's displayed.
class LabReadout {
  const LabReadout({required this.label, required this.value, this.unit});

  final String label;
  final String value;
  final String? unit;
}

/// The contract every lab implements (docs/INTERACTIVES.md §1). A lab is a
/// pure function of its [LabState]: no global state, no `DateTime.now()`,
/// nothing that would make it un-golden-testable. `paint` must not
/// allocate — cache any `Path`/`Paint` a lab needs across frames.
abstract class ConceptLab {
  String get id;
  String get title;
  String get whatToNotice;

  List<LabPreset> get presets;
  LabChallenge get challenge;

  Widget controls(
    BuildContext context,
    LabState state,
    ValueChanged<LabState> onChanged,
  );

  void paint(Canvas canvas, Size size, LabState state, AtlasTokens tokens);

  List<LabReadout> readouts(LabState state);

  /// Rendered instead of [paint] when
  /// `MediaQuery.of(context).disableAnimations` is true. Must still
  /// communicate the concept, not just freeze mid-frame.
  void paintStaticFrame(Canvas canvas, Size size, AtlasTokens tokens);
}
