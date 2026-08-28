import 'dart:io';

import 'src/validator.dart';

/// Validates everything under `content/topics/` against the rules in
/// docs/CONTENT_SCHEMA.md §7. Exits non-zero on the first failure class
/// found, printing every instance of every failure, plus a per-topic
/// completeness table.
///
/// Usage: `dart run tool/validate_content.dart [--strict] [--content-dir=path]`
/// `--strict` is accepted for CI-script compatibility; validation is always
/// run at full strictness. A tagged release (`GITHUB_REF` starting with
/// `refs/tags/v`) additionally requires every source's `id_verified: true`.
void main(List<String> args) {
  var contentDirPath = 'content/topics';
  for (final arg in args) {
    if (arg.startsWith('--content-dir=')) {
      contentDirPath = arg.substring('--content-dir='.length);
    }
  }

  final isTaggedRelease = (Platform.environment['GITHUB_REF'] ?? '').startsWith(
    'refs/tags/v',
  );

  final result = validateAll(
    Directory(contentDirPath),
    isTaggedRelease: isTaggedRelease,
  );

  _printCompletenessTable(result.topics);

  if (result.issues.isEmpty) {
    stdout.writeln(
      '\nvalidate_content: clean (${result.topics.length} topic(s)).',
    );
    return;
  }

  stdout.writeln(
    '\nvalidate_content: ${result.issues.length} issue(s) found:\n',
  );
  final byClass = <int, List<ValidationIssue>>{};
  for (final issue in result.issues) {
    byClass.putIfAbsent(issue.failureClass, () => []).add(issue);
  }
  for (final failureClass in byClass.keys.toList()..sort()) {
    stdout.writeln('-- class $failureClass --');
    for (final issue in byClass[failureClass]!) {
      stdout.writeln('  $issue');
    }
  }
  exitCode = 1;
}

void _printCompletenessTable(List<ParsedTopic> topics) {
  if (topics.isEmpty) {
    stdout.writeln('No topics found.');
    return;
  }
  stdout.writeln(
    '${'Topic'.padRight(28)}${'T1'.padRight(5)}${'T2'.padRight(5)}'
    '${'T3'.padRight(5)}${'T4'.padRight(5)}${'checks'.padRight(8)}sources',
  );
  for (final t in topics) {
    String mark(String tier) => t.tierMarkdown[tier] != null ? 'x' : '-';
    final checksCount = (t.checksYaml?['items'] as Iterable?)?.length ?? 0;
    final sourcesCount = (t.sourcesYaml?['sources'] as Iterable?)?.length ?? 0;
    stdout.writeln(
      '${t.id.padRight(28)}${mark('t1').padRight(5)}'
      '${mark('t2').padRight(5)}${mark('t3').padRight(5)}'
      '${mark('t4').padRight(5)}${'$checksCount'.padRight(8)}$sourcesCount',
    );
  }
}
