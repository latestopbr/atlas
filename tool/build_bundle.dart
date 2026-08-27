import 'dart:io';

import 'src/bundle_builder.dart';

/// Builds `assets/content_bundle.json` from `content/topics/` — the only
/// content the app reads at runtime (docs/ARCHITECTURE.md §5). Run this
/// after `dart run tool/validate_content.dart` passes; it does not
/// re-validate.
///
/// Usage: `dart run tool/build_bundle.dart [--content-dir=path] [--out=path]`
void main(List<String> args) {
  var contentDirPath = 'content/topics';
  var outPath = 'assets/content_bundle.json';
  for (final arg in args) {
    if (arg.startsWith('--content-dir=')) {
      contentDirPath = arg.substring('--content-dir='.length);
    } else if (arg.startsWith('--out=')) {
      outPath = arg.substring('--out='.length);
    }
  }

  final bundle = buildBundle(Directory(contentDirPath));
  writeBundle(bundle, File(outPath));

  final topicCount = (bundle['topics'] as Map).length;
  stdout.writeln('build_bundle: wrote $outPath ($topicCount topic(s)).');
}
