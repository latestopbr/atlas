import 'package:atlas/domain/content/content_block.dart';
import 'package:atlas/domain/content/inline_node.dart';

/// Parses the extended-Markdown subset from docs/CONTENT_SCHEMA.md §3 into
/// the [ContentBlock] AST. Runs only at build time
/// (docs/ARCHITECTURE.md §5) — the app never parses markdown at runtime.
List<ContentBlock> parseMarkdown(String source) {
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  return _parseBlocks(lines, 0, lines.length);
}

List<ContentBlock> _parseBlocks(List<String> lines, int start, int end) {
  final blocks = <ContentBlock>[];
  var i = start;

  while (i < end) {
    final line = lines[i];

    if (line.trim().isEmpty) {
      i++;
      continue;
    }

    if (line.startsWith('```')) {
      final language = line.substring(3).trim();
      final buffer = StringBuffer();
      var j = i + 1;
      while (j < end && !lines[j].startsWith('```')) {
        buffer.writeln(lines[j]);
        j++;
      }
      blocks.add(
        CodeBlock(
          language: language.isEmpty ? null : language,
          code: buffer.toString().trimRight(),
        ),
      );
      i = j + 1;
      continue;
    }

    final labMatch = _labEmbedPattern.firstMatch(line);
    if (labMatch != null) {
      blocks.add(LabEmbedBlock(labMatch.group(1)!));
      i++;
      continue;
    }

    final directiveMatch = _directiveOpenPattern.firstMatch(line);
    if (directiveMatch != null) {
      final kind = directiveMatch.group(1)!;
      var j = i + 1;
      while (j < end && lines[j].trim() != ':::') {
        j++;
      }
      final children = _parseBlocks(lines, i + 1, j);
      blocks.add(
        switch (kind) {
          'worked' => WorkedDirective(children),
          'aside' => AsideDirective(children),
          'warn' => WarnDirective(children),
          _ => throw FormatException('Unknown directive ":::  $kind"'),
        },
      );
      i = j + 1;
      continue;
    }

    if (line.trim().startsWith(r'$$') &&
        line.trim().endsWith(r'$$') &&
        line.trim().length > 4) {
      final inner = line.trim();
      blocks.add(DisplayMathBlock(inner.substring(2, inner.length - 2).trim()));
      i++;
      continue;
    }
    if (line.trim() == r'$$') {
      final buffer = StringBuffer();
      var j = i + 1;
      while (j < end && lines[j].trim() != r'$$') {
        buffer.writeln(lines[j]);
        j++;
      }
      blocks.add(DisplayMathBlock(buffer.toString().trim()));
      i = j + 1;
      continue;
    }

    final headingMatch = _headingPattern.firstMatch(line);
    if (headingMatch != null) {
      final level = headingMatch.group(1)!.length;
      var text = headingMatch.group(2)!.trim();
      String? anchorId;
      final anchorMatch = _anchorPattern.firstMatch(text);
      if (anchorMatch != null) {
        anchorId = anchorMatch.group(1);
        text = text.substring(0, anchorMatch.start).trim();
      }
      blocks.add(
        HeadingBlock(
          level: level,
          spans: parseInline(text),
          anchorId: anchorId,
        ),
      );
      i++;
      continue;
    }

    if (line.trimLeft().startsWith('- ')) {
      final items = <List<InlineNode>>[];
      var j = i;
      while (j < end && lines[j].trimLeft().startsWith('- ')) {
        items.add(parseInline(lines[j].trimLeft().substring(2).trim()));
        j++;
      }
      blocks.add(BulletListBlock(items));
      i = j;
      continue;
    }

    // Paragraph: consecutive non-blank, non-special lines.
    final buffer = StringBuffer(line);
    var j = i + 1;
    while (j < end &&
        lines[j].trim().isNotEmpty &&
        !lines[j].startsWith('```') &&
        !lines[j].startsWith('#') &&
        !lines[j].trimLeft().startsWith('- ') &&
        _directiveOpenPattern.firstMatch(lines[j]) == null &&
        lines[j].trim() != ':::') {
      buffer.write(' ${lines[j].trim()}');
      j++;
    }
    blocks.add(ParagraphBlock(parseInline(buffer.toString().trim())));
    i = j;
  }

  return blocks;
}

final RegExp _headingPattern = RegExp(r'^(#{1,6})\s+(.*)$');
final RegExp _anchorPattern = RegExp(r'\{#([a-z0-9-]+)\}\s*$');
final RegExp _directiveOpenPattern = RegExp(r'^:::\s*(worked|aside|warn)\b');
final RegExp _labEmbedPattern = RegExp(
  r'''^:::\s*lab\s+id="([a-z0-9-]+)"\s*:::''',
);

/// Master inline tokenizer: term links, citations, inline math, bold,
/// italic, code spans — in priority order so `**bold**` is never partially
/// consumed as `*italic*`.
final RegExp _inlinePattern = RegExp(
  r'\[\[(?<termId>[a-z0-9-]+)(?:\|(?<termDisplay>[^\]]+))?\]\]'
  r'|\$(?<math>[^$\n]+)\$'
  r'|\[(?<cite>[a-z][a-z0-9]*)\]'
  r'|\*\*(?<bold>[^*]+)\*\*'
  r'|\*(?<italic>[^*]+)\*'
  '|`(?<code>[^`]+)`',
);

List<InlineNode> parseInline(String text) {
  final nodes = <InlineNode>[];
  var cursor = 0;

  for (final match in _inlinePattern.allMatches(text)) {
    if (match.start > cursor) {
      nodes.add(PlainText(text.substring(cursor, match.start)));
    }
    final termId = match.namedGroup('termId');
    final math = match.namedGroup('math');
    final cite = match.namedGroup('cite');
    final bold = match.namedGroup('bold');
    final italic = match.namedGroup('italic');
    final code = match.namedGroup('code');

    if (termId != null) {
      nodes.add(TermLink(termId, match.namedGroup('termDisplay') ?? termId));
    } else if (math != null) {
      nodes.add(InlineMath(math));
    } else if (cite != null) {
      nodes.add(Citation(cite));
    } else if (bold != null) {
      nodes.add(BoldText(bold));
    } else if (italic != null) {
      nodes.add(ItalicText(italic));
    } else if (code != null) {
      nodes.add(CodeSpan(code));
    }
    cursor = match.end;
  }
  if (cursor < text.length) {
    nodes.add(PlainText(text.substring(cursor)));
  }
  if (nodes.isEmpty) nodes.add(const PlainText(''));
  return nodes;
}
