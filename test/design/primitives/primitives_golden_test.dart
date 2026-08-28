import 'package:atlas/design/primitives/callout.dart';
import 'package:atlas/design/primitives/misconception_block.dart';
import 'package:atlas/design/primitives/not_this_line.dart';
import 'package:atlas/design/primitives/plate_frame.dart';
import 'package:atlas/design/primitives/readout.dart';
import 'package:atlas/design/primitives/registration_marks.dart';
import 'package:atlas/design/primitives/source_list.dart';
import 'package:atlas/design/primitives/term_chip.dart';
import 'package:atlas/design/primitives/tier_selector.dart';
import 'package:atlas/design/primitives/worked_block.dart';
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

import '../golden_helpers.dart';

void main() {
  testGoldens('PlateFrame', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'plate_frame',
      Builder(
        builder: (context) {
          final tokens = Theme.of(context).extension<AtlasTokens>()!;
          return PlateFrame(
            plateNumber: 25,
            familyLabel: 'TRANSFORMERS',
            prereqLabel: '4 PREREQS',
            tiersRead: const [true, true, false, false],
            child: SizedBox(
              height: 60,
              child: Center(
                child: Text(
                  'diagram goes here',
                  style: tokens.typography.body.copyWith(
                    color: tokens.colors.inkSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      size: const Size(360, 260),
    );
  });

  testGoldens('Callout', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'callout',
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Callout(number: 1, onTap: () {}),
          Callout(number: 2, onTap: () {}, active: true),
        ],
      ),
      size: const Size(200, 100),
    );
  });

  testGoldens('RegistrationMarks', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'registration_marks',
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RegistrationMarks(corner: PlateCorner.topLeft, read: true),
          SizedBox(width: 12),
          RegistrationMarks(corner: PlateCorner.topRight, read: false),
        ],
      ),
      size: const Size(160, 80),
    );
  });

  testGoldens('TierSelector', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'tier_selector',
      TierSelector(
        labels: const ['Field Note', 'Anatomy', 'Meas', 'Wild'],
        selectedIndex: 1,
        onChanged: (_) {},
      ),
      size: const Size(360, 80),
    );
  });

  testGoldens('Readout', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'readout',
      const Readout(label: 'attn[2,1]', value: '0.401', unit: 'wt'),
      size: const Size(200, 100),
    );
  });

  testGoldens('TermChip', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'term_chip',
      Wrap(
        spacing: 8,
        children: [
          TermChip(label: 'embeddings', isResolved: true, onTap: () {}),
          const TermChip(label: 'multi-head attention', isResolved: false),
        ],
      ),
      size: const Size(360, 100),
    );
  });

  testGoldens('MisconceptionBlock', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'misconception_block',
      const MisconceptionBlock(
        claim: 'Attention means the model is "focusing" like a person.',
        tempting:
            'The name, and every popular diagram, borrows a cognitive '
            'metaphor.',
        truth:
            'It is a weighted average whose weights come from a softmax '
            'over dot products.',
      ),
      size: const Size(360, 260),
    );
  });

  testGoldens('SourceList', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'source_list',
      const SourceList(
        sources: [
          (
            key: 'vaswani2017',
            title: 'Attention Is All You Need',
            authors: 'Vaswani et al.',
            year: 2017,
            venue: 'NeurIPS',
            identifier: 'arXiv:1706.03762',
          ),
          (
            key: 'bahdanau2015',
            title:
                'Neural Machine Translation by Jointly Learning to Align '
                'and Translate',
            authors: 'Bahdanau et al.',
            year: 2015,
            venue: 'ICLR',
            identifier: 'arXiv:1409.0473',
          ),
        ],
      ),
      size: const Size(360, 200),
    );
  });

  testGoldens('NotThisLine', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'not_this_line',
      const NotThisLine(
        text:
            'Not the same as encoder-decoder attention, where queries '
            'come from the decoder and keys from the encoder.',
      ),
      size: const Size(360, 100),
    );
  });

  testGoldens('WorkedBlock', (tester) async {
    await expectPrimitiveGolden(
      tester,
      'worked_block',
      const WorkedBlock(
        child: Text('score = q . k / sqrt(2) = 0.70711'),
      ),
      size: const Size(360, 140),
    );
  });
}
