import 'package:atlas/domain/content/inline_node.dart';

/// Block-level content within one tier body — the pre-parsed markdown AST
/// (docs/ARCHITECTURE.md §5, docs/CONTENT_SCHEMA.md §3).
sealed class ContentBlock {
  const ContentBlock();

  Map<String, dynamic> toJson();

  static ContentBlock fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    List<InlineNode> spans(String key) => (json[key] as List)
        .map((e) => InlineNode.fromJson(e as Map<String, dynamic>))
        .toList();
    List<ContentBlock> children(String key) => (json[key] as List)
        .map((e) => ContentBlock.fromJson(e as Map<String, dynamic>))
        .toList();

    return switch (type) {
      'heading' => HeadingBlock(
        level: json['level'] as int,
        spans: spans('spans'),
        anchorId: json['anchorId'] as String?,
      ),
      'paragraph' => ParagraphBlock(spans('spans')),
      'bullet_list' => BulletListBlock(
        (json['items'] as List)
            .map(
              (item) => (item as List)
                  .map((e) => InlineNode.fromJson(e as Map<String, dynamic>))
                  .toList(),
            )
            .toList(),
      ),
      'code' => CodeBlock(
        language: json['language'] as String?,
        code: json['code'] as String,
      ),
      'display_math' => DisplayMathBlock(json['latex'] as String),
      'worked' => WorkedDirective(children('children')),
      'aside' => AsideDirective(children('children')),
      'warn' => WarnDirective(children('children')),
      'lab_embed' => LabEmbedBlock(json['labId'] as String),
      _ => throw FormatException('Unknown block type "$type"'),
    };
  }
}

class HeadingBlock extends ContentBlock {
  const HeadingBlock({required this.level, required this.spans, this.anchorId});
  final int level;
  final List<InlineNode> spans;
  final String? anchorId;
  @override
  Map<String, dynamic> toJson() => {
    'type': 'heading',
    'level': level,
    'spans': spans.map((s) => s.toJson()).toList(),
    'anchorId': anchorId,
  };
}

class ParagraphBlock extends ContentBlock {
  const ParagraphBlock(this.spans);
  final List<InlineNode> spans;
  @override
  Map<String, dynamic> toJson() => {
    'type': 'paragraph',
    'spans': spans.map((s) => s.toJson()).toList(),
  };
}

class BulletListBlock extends ContentBlock {
  const BulletListBlock(this.items);
  final List<List<InlineNode>> items;
  @override
  Map<String, dynamic> toJson() => {
    'type': 'bullet_list',
    'items': items.map((item) => item.map((s) => s.toJson()).toList()).toList(),
  };
}

class CodeBlock extends ContentBlock {
  const CodeBlock({required this.code, this.language});
  final String? language;
  final String code;
  @override
  Map<String, dynamic> toJson() => {
    'type': 'code',
    'language': language,
    'code': code,
  };
}

/// `$$...$$` on its own line.
class DisplayMathBlock extends ContentBlock {
  const DisplayMathBlock(this.latex);
  final String latex;
  @override
  Map<String, dynamic> toJson() => {'type': 'display_math', 'latex': latex};
}

/// `::: worked ... :::` — a worked numeric example.
class WorkedDirective extends ContentBlock {
  const WorkedDirective(this.children);
  final List<ContentBlock> children;
  @override
  Map<String, dynamic> toJson() => {
    'type': 'worked',
    'children': children.map((c) => c.toJson()).toList(),
  };
}

/// `::: aside ... :::` — a margin note.
class AsideDirective extends ContentBlock {
  const AsideDirective(this.children);
  final List<ContentBlock> children;
  @override
  Map<String, dynamic> toJson() => {
    'type': 'aside',
    'children': children.map((c) => c.toJson()).toList(),
  };
}

/// `::: warn ... :::` — a failure-mode callout.
class WarnDirective extends ContentBlock {
  const WarnDirective(this.children);
  final List<ContentBlock> children;
  @override
  Map<String, dynamic> toJson() => {
    'type': 'warn',
    'children': children.map((c) => c.toJson()).toList(),
  };
}

/// `::: lab id="..." :::` — an embedded ConceptLab.
class LabEmbedBlock extends ContentBlock {
  const LabEmbedBlock(this.labId);
  final String labId;
  @override
  Map<String, dynamic> toJson() => {'type': 'lab_embed', 'labId': labId};
}
