import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';

/// `lib/domain/` and `lib/core/` are plain Dart: they must be testable
/// without a widget binding, and the mastery/FSRS/ability-estimation logic
/// must be provably deterministic (docs/ARCHITECTURE.md §1).
///
/// This flags any import of `dart:ui` or a `package:flutter*` package from
/// those two directories.
class DomainNoFlutterImport extends DartLintRule {
  const DomainNoFlutterImport() : super(code: _code);

  static const _code = LintCode(
    name: 'atlas_domain_no_flutter_import',
    problemMessage:
        'lib/domain and lib/core must be pure Dart — no Flutter import here.',
    correctionMessage:
        'Move Flutter-dependent code to lib/design, lib/features, or lib/labs.',
  );

  static const _pureDartDirs = ['/lib/domain/', '/lib/core/'];

  @override
  void run(
    CustomLintResolver resolver,
    ErrorReporter reporter,
    CustomLintContext context,
  ) {
    final path = resolver.source.fullName.replaceAll(r'\', '/');
    final inPureDartLayer = _pureDartDirs.any(path.contains);
    if (!inPureDartLayer) return;

    context.registry.addImportDirective((node) {
      final uriValue = node.uri.stringValue;
      if (uriValue == null) return;
      if (_isFlutterImport(uriValue)) {
        reporter.atNode(node, _code);
      }
    });
  }

  static bool _isFlutterImport(String uri) {
    if (uri == 'dart:ui') return true;
    if (!uri.startsWith('package:')) return false;
    final withoutScheme = uri.substring('package:'.length);
    final packageName = withoutScheme.split('/').first;
    return packageName == 'flutter' || packageName.startsWith('flutter_');
  }
}
