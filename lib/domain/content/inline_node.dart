import 'package:equatable/equatable.dart';

/// Inline content within a paragraph, list item, or heading — the leaves of
/// the pre-parsed markdown AST (docs/ARCHITECTURE.md §5). Parsed once at
/// build time by `tool/build_bundle.dart`; the app only deserialises.
sealed class InlineNode extends Equatable {
  const InlineNode();

  Map<String, dynamic> toJson();

  static InlineNode fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    return switch (type) {
      'text' => PlainText(json['text'] as String),
      'bold' => BoldText(json['text'] as String),
      'italic' => ItalicText(json['text'] as String),
      'code' => CodeSpan(json['text'] as String),
      'math' => InlineMath(json['latex'] as String),
      'term' => TermLink(json['topicId'] as String, json['display'] as String),
      'cite' => Citation(json['key'] as String),
      _ => throw FormatException('Unknown inline node type "$type"'),
    };
  }
}

class PlainText extends InlineNode {
  const PlainText(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
  @override
  Map<String, dynamic> toJson() => {'type': 'text', 'text': text};
}

class BoldText extends InlineNode {
  const BoldText(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
  @override
  Map<String, dynamic> toJson() => {'type': 'bold', 'text': text};
}

class ItalicText extends InlineNode {
  const ItalicText(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
  @override
  Map<String, dynamic> toJson() => {'type': 'italic', 'text': text};
}

class CodeSpan extends InlineNode {
  const CodeSpan(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
  @override
  Map<String, dynamic> toJson() => {'type': 'code', 'text': text};
}

/// Inline `$...$` LaTeX.
class InlineMath extends InlineNode {
  const InlineMath(this.latex);
  final String latex;
  @override
  List<Object?> get props => [latex];
  @override
  Map<String, dynamic> toJson() => {'type': 'math', 'latex': latex};
}

/// `[[topic-id]]` or `[[topic-id|display text]]`.
class TermLink extends InlineNode {
  const TermLink(this.topicId, this.display);
  final String topicId;
  final String display;
  @override
  List<Object?> get props => [topicId, display];
  @override
  Map<String, dynamic> toJson() => {
    'type': 'term',
    'topicId': topicId,
    'display': display,
  };
}

/// `[key]` referencing an entry in that topic's sources.yaml.
class Citation extends InlineNode {
  const Citation(this.key);
  final String key;
  @override
  List<Object?> get props => [key];
  @override
  Map<String, dynamic> toJson() => {'type': 'cite', 'key': key};
}
