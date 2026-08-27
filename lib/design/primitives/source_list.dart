import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/design/tokens/colors.dart';
import 'package:flutter/material.dart';

/// One citation, as consumed by [SourceList]. A local, presentation-only
/// shape — `lib/design` cannot import the domain `Source` entity.
typedef SourceEntry = ({
  String key,
  String title,
  String authors,
  int year,
  String venue,
  String identifier,
});

/// The source list at the foot of a plate — key, title, authors, year,
/// venue, identifier, one per line, separated by hairline rules
/// (docs/CONTENT_SCHEMA.md §5).
class SourceList extends StatelessWidget {
  const SourceList({required this.sources, super.key});

  final List<SourceEntry> sources;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < sources.length; i++) ...[
          if (i > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.spacing.s8),
              child: Divider(height: 1, thickness: 1, color: colors.ruleHair),
            ),
          _SourceRow(entry: sources[i], tokens: tokens, colors: colors),
        ],
      ],
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.entry,
    required this.tokens,
    required this.colors,
  });

  final SourceEntry entry;
  final AtlasTokens tokens;
  final AtlasColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '[${entry.key}] ${entry.title}',
          style: tokens.typography.bodySmall.copyWith(
            color: colors.inkPrimary,
          ),
        ),
        SizedBox(height: tokens.spacing.s4),
        Text(
          '${entry.authors} · ${entry.year} · ${entry.venue} · '
          '${entry.identifier}',
          style: tokens.typography.dataSmall.copyWith(
            color: colors.inkTertiary,
          ),
        ),
      ],
    );
  }
}
