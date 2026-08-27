import 'package:atlas/domain/content/content_block.dart';
import 'package:atlas/domain/content/inline_node.dart';
import 'package:atlas/domain/content/topic.dart';
import 'package:flutter_test/flutter_test.dart';

Topic _buildTopic() => Topic(
  id: 'self-attention',
  plateNumber: 25,
  family: Family.transformers,
  title: 'Self-Attention',
  line: 'Every token asks every other token how much it matters.',
  card60: 'Sixty seconds of prose.',
  prerequisites: ['matrices-transformations', 'embeddings-representations'],
  related: ['multi-head-attention', 'positional-encoding'],
  tiers: {
    Tier.t1: const TierContent(
      blocks: [
        ParagraphBlock([PlainText('field note')]),
      ],
      estimatedMinutes: 3,
    ),
  },
  misconceptions: const [
    Misconception(
      id: 'attention-is-attention',
      claim: 'claim',
      tempting: 'tempting',
      truth: 'truth',
    ),
  ],
  notThis: 'Not encoder-decoder attention.',
  selfChecks: const ['a', 'b', 'c'],
  labIds: const ['attention-heatmap'],
  sources: const [
    Source(
      key: 'vaswani2017',
      title: 'Attention Is All You Need',
      authors: 'Vaswani et al.',
      year: 2017,
      venue: 'NeurIPS',
      identifier: 'arXiv:1706.03762',
      idVerified: true,
    ),
  ],
  plateDiagram: const PlateDiagram(
    painterId: 'AttentionPlatePainter',
    callouts: [Callout(n: 1, label: 'QUERY', anchor: 't2#queries')],
  ),
  volatile: false,
);

void main() {
  test('a Topic can be constructed with exactly 3 self-checks', () {
    final topic = _buildTopic();
    expect(topic.selfChecks, hasLength(3));
  });

  test('constructing a Topic with != 3 self-checks throws', () {
    expect(
      () => Topic(
        id: 'x',
        plateNumber: 1,
        family: Family.foundations,
        title: 'x',
        line: 'x',
        card60: 'x',
        prerequisites: const [],
        related: const [],
        tiers: const {},
        misconceptions: const [],
        notThis: 'x',
        selfChecks: const ['only-one'],
        labIds: const [],
        sources: const [],
        plateDiagram: const PlateDiagram(painterId: 'X', callouts: []),
        volatile: false,
      ),
      throwsA(isA<AssertionError>()),
    );
  });

  test('familyFromId maps every family enum name', () {
    for (final family in Family.values) {
      expect(familyFromId(family.name), family);
    }
  });

  test('familyFromId throws on an unknown id', () {
    expect(() => familyFromId('not-a-family'), throwsFormatException);
  });
}
