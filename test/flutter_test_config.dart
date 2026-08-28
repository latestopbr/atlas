import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:google_fonts/google_fonts.dart';

/// Wraps every test in this directory tree. Loads the real bundled fonts
/// (docs/DESIGN_SYSTEM.md §3) so golden tests render actual glyphs instead
/// of the default test font, asserts `google_fonts` never tries to hit the
/// network (the app is offline forever, SPEC.md §7 P7), and pins every
/// golden — regardless of which subdirectory the test file lives in — to
/// `test/goldens/`, per docs/ARCHITECTURE.md §7.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await loadAppFonts();

  // LocalFileComparator resolves golden paths relative to the *test file's*
  // directory by default. Anchoring it at a synthetic file directly under
  // test/ instead means a plain 'goldens/<name>.png' from fileNameFactory
  // always lands in test/goldens/, no matter where the *_test.dart file is.
  goldenFileComparator = LocalFileComparator(
    Uri.file('${Directory.current.path}/test/_anchor_test.dart'),
  );

  return GoldenToolkit.runWithConfiguration(
    () async {
      await testMain();
    },
    config: GoldenToolkitConfiguration(
      fileNameFactory: (name) => 'goldens/$name.png',
    ),
  );
}
