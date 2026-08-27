import 'package:atlas_lints/src/domain_no_flutter_import.dart';
import 'package:atlas_lints/src/layer_boundary_import.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';

/// Entrypoint required by `custom_lint`: `lib/<package_name>.dart` must
/// export a `createPlugin()` function.
PluginBase createPlugin() => _AtlasLints();

class _AtlasLints extends PluginBase {
  @override
  List<LintRule> getLintRules(CustomLintConfigs configs) => [
        DomainNoFlutterImport(),
        LayerBoundaryImport(),
      ];
}
