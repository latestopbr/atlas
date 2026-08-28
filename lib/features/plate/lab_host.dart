import 'package:atlas/design/primitives/readout.dart' as design;
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/labs/concept_lab.dart';
import 'package:flutter/material.dart';

/// The chrome every lab shares, identical across all 50
/// (docs/INTERACTIVES.md §1): controls, canvas, live readouts,
/// `whatToNotice`, then a challenge bar. Lab state lives here, local to
/// this widget (docs/ARCHITECTURE.md §2) — it never leaks into app-wide
/// state.
class LabHost extends StatefulWidget {
  const LabHost({required this.lab, super.key});

  final ConceptLab lab;

  @override
  State<LabHost> createState() => _LabHostState();
}

class _LabHostState extends State<LabHost> {
  late LabState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.lab.presets.first.build();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final lab = widget.lab;
    final challengeMet = lab.challenge.isSatisfied(_state);
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return Container(
      padding: EdgeInsets.all(tokens.spacing.s16),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceInset,
        borderRadius: BorderRadius.circular(tokens.shape.radius6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(lab.title, style: tokens.typography.displaySection),
          SizedBox(height: tokens.spacing.s12),
          Wrap(
            spacing: 8,
            children: [
              for (final preset in lab.presets)
                ActionChip(
                  label: Text(preset.label),
                  onPressed: () => setState(() => _state = preset.build()),
                ),
            ],
          ),
          SizedBox(height: tokens.spacing.s12),
          lab.controls(
            context,
            _state,
            (next) => setState(() => _state = next),
          ),
          SizedBox(height: tokens.spacing.s16),
          Container(
            decoration: BoxDecoration(
              color: tokens.colors.surfacePlate,
              border: Border.all(
                color: tokens.colors.ruleStrong,
                width: tokens.shape.strokePrimary,
              ),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: CustomPaint(
                painter: _LabPainter(
                  lab: lab,
                  state: _state,
                  tokens: tokens,
                  static: disableAnimations,
                ),
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.s16),
          Wrap(
            spacing: tokens.spacing.s24,
            runSpacing: tokens.spacing.s8,
            children: [
              for (final readout in lab.readouts(_state))
                design.Readout(
                  label: readout.label,
                  value: readout.value,
                  unit: readout.unit,
                ),
            ],
          ),
          SizedBox(height: tokens.spacing.s16),
          Text(
            lab.whatToNotice,
            style: tokens.typography.bodySmall.copyWith(
              color: tokens.colors.inkSecondary,
            ),
          ),
          SizedBox(height: tokens.spacing.s16),
          Container(
            padding: EdgeInsets.all(tokens.spacing.s12),
            decoration: BoxDecoration(
              color: challengeMet
                  ? tokens.colors.spotIndigoWash
                  : tokens.colors.surfacePlate,
              border: Border.all(
                color: challengeMet
                    ? tokens.colors.spotIndigo
                    : tokens.colors.ruleHair,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  challengeMet
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: challengeMet
                      ? tokens.colors.spotIndigo
                      : tokens.colors.inkTertiary,
                  size: 20,
                ),
                SizedBox(width: tokens.spacing.s8),
                Expanded(
                  child: Text(
                    lab.challenge.description,
                    style: tokens.typography.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabPainter extends CustomPainter {
  _LabPainter({
    required this.lab,
    required this.state,
    required this.tokens,
    required this.static,
  });

  final ConceptLab lab;
  final LabState state;
  final AtlasTokens tokens;
  final bool static;

  @override
  void paint(Canvas canvas, Size size) {
    if (static) {
      lab.paintStaticFrame(canvas, size, tokens);
    } else {
      lab.paint(canvas, size, state, tokens);
    }
  }

  @override
  bool shouldRepaint(covariant _LabPainter oldDelegate) =>
      oldDelegate.state != state ||
      oldDelegate.tokens != tokens ||
      oldDelegate.static != static;
}
