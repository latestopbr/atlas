import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:path/path.dart' as p;

/// Enforces the layer dependency rules from docs/ARCHITECTURE.md §1:
///
/// ```
/// core     -> core, dart:*
/// domain   -> domain, core, dart:*
/// design   -> design, core, flutter, dart:*
/// data     -> data, domain, core, dart:*
/// labs     -> labs, design, domain, core, dart:*
/// features -> features, design, domain, data, labs, core, dart:*
/// app      -> app, features, design, domain, data, labs, core, dart:*
/// ```
///
/// Only imports that resolve into another `lib/<layer>/` directory of this
/// package are checked; external packages and `dart:*` imports are out of
/// scope for this rule (the domain/core "no Flutter" rule is separate, see
/// [DomainNoFlutterImport]).
class LayerBoundaryImport extends DartLintRule {
  const LayerBoundaryImport() : super(code: _code);

  static const _code = LintCode(
    name: 'atlas_layer_boundary_violation',
    problemMessage: 'This import crosses a layer boundary that is not allowed.',
    correctionMessage: 'See docs/ARCHITECTURE.md §1 for the allowed layer graph.',
  );

  static const _layers = [
    'core',
    'domain',
    'design',
    'data',
    'labs',
    'features',
    'app',
  ];

  static const _allowed = <String, Set<String>>{
    'core': {'core'},
    'domain': {'domain', 'core'},
    'design': {'design', 'core'},
    'data': {'data', 'domain', 'core'},
    'labs': {'labs', 'design', 'domain', 'core'},
    'features': {'features', 'design', 'domain', 'data', 'labs', 'core'},
    'app': {'app', 'features', 'design', 'domain', 'data', 'labs', 'core'},
  };

  /// Returns the atlas layer a `lib/`-relative path belongs to, or null if
  /// the path isn't inside a recognised layer directory (e.g. `lib/main.dart`
  /// itself, which counts as part of `app`).
  static String? _layerOfLibRelativePath(String libRelativePath) {
    final segments = p.split(libRelativePath);
    if (segments.isEmpty) return null;
    final first = segments.first;
    if (_layers.contains(first)) return first;
    return null;
  }

  /// Extracts the `lib/`-relative path from an absolute file path, or null
  /// if the path isn't inside this package's `lib/` directory.
  static String? _libRelative(String absolutePath) {
    final normalized = absolutePath.replaceAll(r'\', '/');
    final marker = '/lib/';
    final index = normalized.lastIndexOf(marker);
    if (index == -1) return null;
    return normalized.substring(index + marker.length);
  }

  @override
  void run(
    CustomLintResolver resolver,
    ErrorReporter reporter,
    CustomLintContext context,
  ) {
    final sourcePath = resolver.source.fullName;
    final sourceLibRelative = _libRelative(sourcePath);
    if (sourceLibRelative == null) return;

    final sourceLayer = _layerOfLibRelativePath(sourceLibRelative) ?? 'app';
    final allowedTargets = _allowed[sourceLayer];
    if (allowedTargets == null) return;

    context.registry.addImportDirective((node) {
      final uriValue = node.uri.stringValue;
      if (uriValue == null) return;

      final targetLibRelative = _resolveTargetLibRelative(
        uriValue,
        sourcePath,
      );
      if (targetLibRelative == null) return; // external package or dart:*

      final targetLayer = _layerOfLibRelativePath(targetLibRelative);
      if (targetLayer == null) return; // e.g. lib/main.dart, not layer-owned

      if (!allowedTargets.contains(targetLayer)) {
        reporter.atNode(node, _code);
      }
    });
  }

  /// Resolves an import URI to a `lib/`-relative path, handling both
  /// `package:atlas/...` and relative (`../foo/bar.dart`) imports. Returns
  /// null for anything outside this package's own `lib/` (external
  /// packages, `dart:*`).
  static String? _resolveTargetLibRelative(String uri, String sourcePath) {
    if (uri.startsWith('package:atlas/')) {
      return uri.substring('package:atlas/'.length);
    }
    if (uri.startsWith('package:') || uri.startsWith('dart:')) {
      return null;
    }
    // Relative import: resolve against the importing file's directory, then
    // re-express relative to lib/.
    final sourceLibRelative = _libRelative(sourcePath);
    if (sourceLibRelative == null) return null;
    final sourceDirLibRelative = p.dirname(sourceLibRelative);
    final joined = p.normalize(p.join(sourceDirLibRelative, uri));
    return joined;
  }
}
