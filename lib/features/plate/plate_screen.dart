import 'dart:async';

import 'package:atlas/data/providers.dart';
import 'package:atlas/design/primitives/callout.dart' as design;
import 'package:atlas/design/primitives/misconception_block.dart';
import 'package:atlas/design/primitives/not_this_line.dart';
import 'package:atlas/design/primitives/plate_frame.dart';
import 'package:atlas/design/primitives/source_list.dart';
import 'package:atlas/design/primitives/tier_selector.dart';
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/domain/content/topic.dart';
import 'package:atlas/features/plate/attention_plate_painter.dart';
import 'package:atlas/features/plate/lab_host.dart';
import 'package:atlas/features/plate/markdown_ast_view.dart';
import 'package:atlas/labs/registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const _tierLabels = ['Field Note', 'Anatomy', 'Meas', 'Wild'];

class PlateScreen extends ConsumerStatefulWidget {
  const PlateScreen({required this.topicId, super.key, this.initialTier});

  final String topicId;
  final String? initialTier;

  @override
  ConsumerState<PlateScreen> createState() => _PlateScreenState();
}

class _PlateScreenState extends ConsumerState<PlateScreen> {
  int _tierIndex = 0;
  final Set<int> _tiersRead = {};
  final Map<String, GlobalKey> _anchorKeys = {};
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final requested = widget.initialTier;
    if (requested != null) {
      final index = Tier.values.indexWhere((t) => t.name == requested);
      if (index != -1) _tierIndex = index;
    }
    _tiersRead.add(_tierIndex);
  }

  void _selectTier(int index) {
    setState(() {
      _tierIndex = index;
      _tiersRead.add(index);
      _anchorKeys.clear();
    });
  }

  void _onCalloutTap(String anchor) {
    final parts = anchor.split('#');
    final tierIndex = Tier.values.indexWhere((t) => t.name == parts[0]);
    if (tierIndex == -1) return;
    if (tierIndex != _tierIndex) {
      setState(() {
        _tierIndex = tierIndex;
        _tiersRead.add(tierIndex);
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _anchorKeys[parts[1]];
      final context = key?.currentContext;
      if (context != null) {
        unawaited(
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 200),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final repositoryAsync = ref.watch(contentRepositoryProvider);

    return Scaffold(
      backgroundColor: tokens.colors.surfacePage,
      appBar: AppBar(
        backgroundColor: tokens.colors.surfacePage,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: repositoryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('$error')),
        data: (repository) {
          final result = repository.getTopic(widget.topicId);
          return result.when(
            err: (failure) => Center(child: Text(failure.message)),
            ok: (topic) => _PlateBody(
              topic: topic,
              tierIndex: _tierIndex,
              tiersRead: _tiersRead,
              anchorKeys: _anchorKeys,
              scrollController: _scrollController,
              onTierChanged: _selectTier,
              onCalloutTap: _onCalloutTap,
              isTermResolved: repository.index.map((e) => e.id).contains,
              onTermTap: (id) {
                if (repository.index.map((e) => e.id).contains(id)) {
                  unawaited(context.push('/plate/$id'));
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class _PlateBody extends StatelessWidget {
  const _PlateBody({
    required this.topic,
    required this.tierIndex,
    required this.tiersRead,
    required this.anchorKeys,
    required this.scrollController,
    required this.onTierChanged,
    required this.onCalloutTap,
    required this.isTermResolved,
    required this.onTermTap,
  });

  final Topic topic;
  final int tierIndex;
  final Set<int> tiersRead;
  final Map<String, GlobalKey> anchorKeys;
  final ScrollController scrollController;
  final ValueChanged<int> onTierChanged;
  final void Function(String anchor) onCalloutTap;
  final bool Function(String topicId) isTermResolved;
  final void Function(String topicId) onTermTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final tier = Tier.values[tierIndex];
    final tierContent = topic.tiers[tier]!;

    return SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.screenHorizontal,
        vertical: tokens.spacing.s16,
      ),
      child: PlateFrame(
        plateNumber: topic.plateNumber,
        familyLabel: topic.family.name.toUpperCase(),
        prereqLabel: '${topic.prerequisites.length} PREREQS',
        tiersRead: [
          for (var i = 0; i < 4; i++) tiersRead.contains(i),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              topic.title,
              style: tokens.typography.displayPlate.copyWith(
                color: tokens.colors.inkPrimary,
              ),
            ),
            SizedBox(height: tokens.spacing.s8),
            Text(
              topic.line,
              style: tokens.typography.bodyLead.copyWith(
                color: tokens.colors.inkSecondary,
              ),
            ),
            SizedBox(height: tokens.spacing.s24),
            AspectRatio(
              aspectRatio: 16 / 6,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: AttentionPlatePainter(tokens: tokens),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stageWidth = constraints.maxWidth / 4;
                      return Stack(
                        children: [
                          for (final callout in topic.plateDiagram.callouts)
                            Positioned(
                              left:
                                  stageWidth * (callout.n - 1) +
                                  stageWidth / 2 -
                                  22,
                              top: 0,
                              child: design.Callout(
                                number: callout.n,
                                onTap: () => onCalloutTap(callout.anchor),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.s24),
            TierSelector(
              labels: _tierLabels,
              selectedIndex: tierIndex,
              onChanged: onTierChanged,
            ),
            SizedBox(height: tokens.spacing.s24),
            MarkdownAstView(
              blocks: tierContent.blocks,
              isTermResolved: isTermResolved,
              onTermTap: onTermTap,
              labBuilder: (labId) {
                final build = labRegistry[labId];
                if (build == null) {
                  return Text(
                    'Lab "$labId" is not registered.',
                    style: tokens.typography.body.copyWith(
                      color: tokens.colors.spotRust,
                    ),
                  );
                }
                return LabHost(lab: build());
              },
              registerAnchor: (anchorId, key) => anchorKeys[anchorId] = key,
            ),
            SizedBox(height: tokens.spacing.s32),
            Text('MISCONCEPTIONS', style: tokens.typography.labelFamily),
            SizedBox(height: tokens.spacing.s16),
            for (var i = 0; i < topic.misconceptions.length; i++) ...[
              MisconceptionBlock(
                claim: topic.misconceptions[i].claim,
                tempting: topic.misconceptions[i].tempting,
                truth: topic.misconceptions[i].truth,
              ),
              SizedBox(height: tokens.spacing.s16),
            ],
            NotThisLine(text: topic.notThis),
            SizedBox(height: tokens.spacing.s32),
            Text('SELF-CHECKS', style: tokens.typography.labelFamily),
            SizedBox(height: tokens.spacing.s12),
            for (final check in topic.selfChecks)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spacing.s8),
                child: Text(
                  'You understand this if you can — $check',
                  style: tokens.typography.body,
                ),
              ),
            SizedBox(height: tokens.spacing.s32),
            Text('SOURCES', style: tokens.typography.labelFamily),
            SizedBox(height: tokens.spacing.s12),
            SourceList(
              sources: [
                for (final source in topic.sources)
                  (
                    key: source.key,
                    title: source.title,
                    authors: source.authors,
                    year: source.year,
                    venue: source.venue,
                    identifier: source.identifier,
                  ),
              ],
            ),
            SizedBox(height: tokens.spacing.s32),
          ],
        ),
      ),
    );
  }
}
