import 'package:atlas/domain/content/content_block.dart';
import 'package:atlas/domain/content/inline_node.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/markdown_parser.dart';

void main() {
  test('heading with an anchor marker', () {
    final blocks = parseMarkdown('## Queries {#queries}');
    expect(blocks, hasLength(1));
    final heading = blocks.single as HeadingBlock;
    expect(heading.level, 2);
    expect(heading.anchorId, 'queries');
    expect(heading.spans, [const PlainText('Queries')]);
  });

  test('heading without an anchor has none', () {
    final heading = parseMarkdown('# Title').single as HeadingBlock;
    expect(heading.anchorId, isNull);
  });

  test('a paragraph with mixed inline content', () {
    final blocks = parseMarkdown(
      r'A [[self-attention|self attention]] example: $q \cdot k$ scores '
      'a claim [vaswani2017], **bold**, *italic*, and `code`.',
    );
    final paragraph = blocks.single as ParagraphBlock;
    expect(
      paragraph.spans.whereType<TermLink>().single,
      isA<TermLink>()
          .having((t) => t.topicId, 'topicId', 'self-attention')
          .having((t) => t.display, 'display', 'self attention'),
    );
    expect(paragraph.spans.whereType<InlineMath>().single.latex, r'q \cdot k');
    expect(paragraph.spans.whereType<Citation>().single.key, 'vaswani2017');
    expect(paragraph.spans.whereType<BoldText>().single.text, 'bold');
    expect(paragraph.spans.whereType<ItalicText>().single.text, 'italic');
    expect(paragraph.spans.whereType<CodeSpan>().single.text, 'code');
  });

  test('a fenced code block preserves its language and body', () {
    final block =
        parseMarkdown('```python\nx = 1\ny = 2\n```').single as CodeBlock;
    expect(block.language, 'python');
    expect(block.code, 'x = 1\ny = 2');
  });

  test('single-line display math', () {
    final block = parseMarkdown(r'$$ E = mc^2 $$').single as DisplayMathBlock;
    expect(block.latex, 'E = mc^2');
  });

  test('multi-line display math', () {
    final block =
        parseMarkdown('\$\$\nE = mc^2\n\$\$').single as DisplayMathBlock;
    expect(block.latex, 'E = mc^2');
  });

  test('a worked directive nests its own blocks', () {
    final directive =
        parseMarkdown(
              '::: worked\nFirst line.\n\nSecond paragraph.\n:::',
            ).single
            as WorkedDirective;
    expect(directive.children, hasLength(2));
    expect(directive.children.every((b) => b is ParagraphBlock), isTrue);
  });

  test('aside and warn directives parse to their own types', () {
    expect(parseMarkdown('::: aside\ntext\n:::').single, isA<AsideDirective>());
    expect(parseMarkdown('::: warn\ntext\n:::').single, isA<WarnDirective>());
  });

  test('a self-closing lab embed', () {
    final block =
        parseMarkdown('::: lab id="attention-heatmap" :::').single
            as LabEmbedBlock;
    expect(block.labId, 'attention-heatmap');
  });

  test('a bullet list groups consecutive items', () {
    final block =
        parseMarkdown('- one\n- two\n- three').single as BulletListBlock;
    expect(block.items, hasLength(3));
    expect((block.items[1].single as PlainText).text, 'two');
  });

  test('bold is not swallowed by the italic pattern', () {
    final paragraph =
        parseMarkdown('**bold** then *italic*').single as ParagraphBlock;
    expect(paragraph.spans.whereType<BoldText>().single.text, 'bold');
    expect(paragraph.spans.whereType<ItalicText>().single.text, 'italic');
  });

  test('a term link with no explicit display text uses the id', () {
    final paragraph =
        parseMarkdown('[[embeddings-representations]]').single
            as ParagraphBlock;
    final link = paragraph.spans.single as TermLink;
    expect(link.topicId, 'embeddings-representations');
    expect(link.display, 'embeddings-representations');
  });

  test('blank lines separate paragraphs', () {
    final blocks = parseMarkdown('one\n\ntwo');
    expect(blocks, hasLength(2));
    expect(blocks.every((b) => b is ParagraphBlock), isTrue);
  });
}
