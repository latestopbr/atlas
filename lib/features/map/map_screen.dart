import 'package:atlas/data/providers.dart';
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The minimal M0 Map: a single node for plate 25. Deliberately has no
/// bottom-nav shell — Drill/Paths/Index/Progress don't exist until later
/// milestones, and tabs that went nowhere would be exactly the kind of
/// stub CLAUDE.md rules out.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final repositoryAsync = ref.watch(contentRepositoryProvider);

    return Scaffold(
      backgroundColor: tokens.colors.surfacePage,
      body: SafeArea(
        child: repositoryAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.s24),
              child: Text(
                "Progress file didn't load — $error",
                style: tokens.typography.body.copyWith(
                  color: tokens.colors.spotRust,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (repository) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'ATLAS',
                  style: tokens.typography.labelFamily.copyWith(
                    color: tokens.colors.inkTertiary,
                  ),
                ),
                SizedBox(height: tokens.spacing.s32),
                for (final entry in repository.index)
                  _MapNode(
                    plateNumber: entry.plateNumber,
                    title: entry.title,
                    onTap: () => context.push('/plate/${entry.id}'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapNode extends StatelessWidget {
  const _MapNode({
    required this.plateNumber,
    required this.title,
    required this.onTap,
  });

  final int plateNumber;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    return Semantics(
      button: true,
      label: 'Open plate $plateNumber, $title',
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 220,
          padding: EdgeInsets.all(tokens.spacing.s24),
          decoration: BoxDecoration(
            color: tokens.colors.surfacePlate,
            border: Border.all(
              color: tokens.colors.ruleStrong,
              width: tokens.shape.strokePrimary,
            ),
          ),
          child: Column(
            children: [
              Text(
                'PLATE ${plateNumber.toString().padLeft(2, '0')}',
                style: tokens.typography.labelMicro.copyWith(
                  color: tokens.colors.inkSecondary,
                ),
              ),
              SizedBox(height: tokens.spacing.s8),
              Text(
                title,
                style: tokens.typography.displaySection.copyWith(
                  color: tokens.colors.inkPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
