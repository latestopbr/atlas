// Reads an lcov.info file (from `flutter test --coverage`) and fails if the
// line-coverage percentage for files under a given path is below --min.
// Usage: dart run tool/check_coverage.dart --path lib/domain --min 85
//        [--lcov coverage/lcov.info]
import 'dart:io';

void main(List<String> args) {
  final options = _parseArgs(args);
  final lcovFile = File(options.lcovPath);
  if (!lcovFile.existsSync()) {
    stderr.writeln(
      'check_coverage: ${options.lcovPath} not found — run '
      '`flutter test --coverage` first.',
    );
    exitCode = 1;
    return;
  }

  var linesFound = 0;
  var linesHit = 0;
  var matchedFiles = 0;
  var currentFileMatches = false;

  for (final line in lcovFile.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final path = line.substring(3).replaceAll(r'\', '/');
      currentFileMatches = path.startsWith('${options.path}/');
      if (currentFileMatches) matchedFiles++;
    } else if (currentFileMatches && line.startsWith('LF:')) {
      linesFound += int.parse(line.substring(3));
    } else if (currentFileMatches && line.startsWith('LH:')) {
      linesHit += int.parse(line.substring(3));
    }
  }

  if (matchedFiles == 0) {
    stderr.writeln(
      'check_coverage: no files under ${options.path} were found in '
      '${options.lcovPath}.',
    );
    exitCode = 1;
    return;
  }

  final percent = linesFound == 0 ? 100.0 : (linesHit / linesFound) * 100;
  final formatted = percent.toStringAsFixed(1);
  stdout.writeln(
    'check_coverage: ${options.path} — $linesHit/$linesFound lines '
    '($formatted%), $matchedFiles file(s).',
  );

  if (percent < options.min) {
    stderr.writeln(
      'check_coverage: $formatted% is below the required ${options.min}% '
      'for ${options.path}.',
    );
    exitCode = 1;
  }
}

class _Options {
  _Options({required this.path, required this.min, required this.lcovPath});

  final String path;
  final double min;
  final String lcovPath;
}

_Options _parseArgs(List<String> args) {
  String? path;
  double? min;
  var lcovPath = 'coverage/lcov.info';

  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--path':
        path = args[++i];
      case '--min':
        min = double.parse(args[++i]);
      case '--lcov':
        lcovPath = args[++i];
    }
  }

  if (path == null || min == null) {
    stderr.writeln(
      'Usage: dart run tool/check_coverage.dart --path <dir> --min '
      '<percent> [--lcov <file>]',
    );
    exit(64);
  }

  return _Options(path: path, min: min, lcovPath: lcovPath);
}
