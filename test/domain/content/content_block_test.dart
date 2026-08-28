import 'package:atlas/domain/content/content_block.dart';
import 'package:atlas/domain/content/inline_node.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InlineNode json round-trip', () {
    final cases = <InlineNode>[
      const PlainText('hello'),
      const BoldText('hello'),
      const ItalicText('hello'),
      const CodeSpan('x = 1'),
      const InlineMath(r'\sqrt{d_k}'),
      const TermLink('self-attention', 'self-attention'),
      const Citation('vaswani2017'),
    ];

    for (final node in cases) {
      test(node.runtimeType.toString(), () {
        final decoded = InlineNode.fromJson(node.toJson());
        expect(decoded.toJson(), node.toJson());
        expect(decoded, equals(node));
      });
    }

    test('fromJson throws on an unknown inline node type', () {
      expect(
        () => InlineNode.fromJson({'type': 'not_a_real_node'}),
        throwsFormatException,
      );
    });

    test('equatable nodes of the same type differ when content differs', () {
      expect(const PlainText('a'), isNot(equals(const PlainText('b'))));
    });
  });

  group('ContentBlock json round-trip', () {
    final cases = <ContentBlock>[
      const HeadingBlock(
        level: 2,
        spans: [PlainText('Queries')],
        anchorId: 'queries',
      ),
      const ParagraphBlock([
        PlainText('a'),
        TermLink('embeddings', 'embeddings'),
      ]),
      const BulletListBlock([
        [PlainText('one')],
        [PlainText('two')],
      ]),
      const CodeBlock(language: 'python', code: 'x = 1'),
      const DisplayMathBlock('E = mc^2'),
      const WorkedDirective([
        ParagraphBlock([PlainText('worked')]),
      ]),
      const AsideDirective([
        ParagraphBlock([PlainText('aside')]),
      ]),
      const WarnDirective([
        ParagraphBlock([PlainText('warn')]),
      ]),
      const LabEmbedBlock('attention-heatmap'),
    ];

    for (final block in cases) {
      test(block.runtimeType.toString(), () {
        final decoded = ContentBlock.fromJson(block.toJson());
        expect(decoded.toJson(), block.toJson());
        expect(decoded, equals(block));
      });
    }
  });

  test('fromJson throws on an unknown block type', () {
    expect(
      () => ContentBlock.fromJson({'type': 'not_a_real_block'}),
      throwsFormatException,
    );
  });

  test('equatable blocks of the same type differ when content differs', () {
    expect(
      const ParagraphBlock([PlainText('a')]),
      isNot(equals(const ParagraphBlock([PlainText('b')]))),
    );
  });
}
