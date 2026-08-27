import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/src/validator.dart';

/// Writes a minimal-but-schema-valid topic under [root]/[id]/, then applies
/// [mutate] so each test can break exactly one thing.
void writeFixtureTopic(
  Directory root,
  String id, {
  List<String> prerequisites = const [],
  void Function(Directory topicDir)? mutate,
}) {
  final dir = Directory(p.join(root.path, id))..createSync(recursive: true);

  File(p.join(dir.path, 'topic.yaml')).writeAsStringSync('''
id: $id
plate: 25
family: transformers
title: Fixture Topic
line: A fixture topic used only by validate_content_test.dart.
card60: >-
  ${List.filled(20, 'word').join(' ')}
prerequisites: [${prerequisites.join(', ')}]
related: []
labs: [attention-heatmap]
plate_diagram:
  painter: FixturePainter
  callouts:
    - n: 1
      label: ONE
      anchor: t2#one
    - n: 2
      label: TWO
      anchor: t2#two
    - n: 3
      label: THREE
      anchor: t2#three
misconceptions:
  - id: fixture-misconception-1
    claim: A claim.
    tempting: Tempting because.
    truth: The truth.
  - id: fixture-misconception-2
    claim: Another claim.
    tempting: Also tempting.
    truth: Also true.
not_this: Not that other thing.
self_checks:
  - You can do the first thing.
  - You can do the second thing.
  - You can do the third thing.
volatile: false
as_of: null
est_minutes: {t1: 3, t2: 9, t3: 14, t4: 7}
''');

  for (final tier in ['t1', 't2', 't3', 't4']) {
    final floor = {'t1': 250, 't2': 700, 't3': 900, 't4': 500}[tier]!;
    final body = StringBuffer()
      ..writeln('# Fixture $tier')
      ..writeln(List.filled(floor + 20, 'word').join(' '));
    if (tier == 't2') {
      body
        ..writeln('\n::: worked')
        ..writeln('1 + 1 = 2')
        ..writeln(':::')
        ..writeln('\n## Anchors {#one}')
        ..writeln('text')
        ..writeln('\n## More {#two}')
        ..writeln('text')
        ..writeln('\n## Even more {#three}')
        ..writeln('text');
    }
    File(p.join(dir.path, '$tier.md')).writeAsStringSync(body.toString());
  }

  File(p.join(dir.path, 'checks.yaml')).writeAsStringSync('''
items:
  - id: $id-01
    type: numeric
    tier: t2
    difficulty: 2
    prompt: A numeric question?
    answer: 1
    tolerance: 0
    unit: things
    explain: Because.
    misconception: null
  - id: $id-02
    type: select_one
    tier: t1
    difficulty: 1
    prompt: A select-one question?
    options:
      - {text: right, correct: true}
      - {text: wrong, misconception: fixture-misconception-1}
    explain: Because.
  - id: $id-03
    type: lab_challenge
    tier: t3
    difficulty: 3
    prompt: Do the lab challenge.
    explain: Because.
  - id: $id-04
    type: order
    tier: t2
    difficulty: 2
    prompt: Order these.
    explain: Because.
  - id: $id-05
    type: repair
    tier: t3
    difficulty: 3
    prompt: Repair this.
    explain: Because.
  - id: $id-06
    type: select_many
    tier: t2
    difficulty: 2
    prompt: Select many.
    explain: Because.
''');

  File(p.join(dir.path, 'sources.yaml')).writeAsStringSync('''
sources:
  - key: fixturesource1
    title: A Fixture Source
    authors: Fixture et al.
    year: 2020
    venue: Fixture Venue
    identifier: arXiv:0000.00000
    id_verified: false
  - key: fixturesource2
    title: Another Fixture Source
    authors: Fixture et al.
    year: 2021
    venue: Fixture Venue
    identifier: arXiv:0000.00001
    id_verified: false
''');

  if (mutate != null) mutate(dir);
}

/// These fixtures stay hermetic — a fake registry with just the one lab id
/// every fixture topic declares — rather than depending on the real
/// lib/labs/registry.dart. [discoverRegisteredLabIds] itself is unit-tested
/// below against the same fake-file format.
File fakeLabRegistry(Directory tempRoot) =>
    File(p.join(tempRoot.path, '_fake_registry.dart'))..writeAsStringSync('''
final labRegistry = {
  'attention-heatmap': () => throw UnimplementedError(),
};
''');

void main() {
  late Directory tempRoot;
  late File labRegistryFile;

  setUp(() {
    tempRoot = Directory.systemTemp.createTempSync('atlas_validate_test_');
    labRegistryFile = fakeLabRegistry(tempRoot);
  });

  tearDown(() {
    tempRoot.deleteSync(recursive: true);
  });

  test('a fully valid fixture topic reports no issues', () {
    writeFixtureTopic(tempRoot, 'self-attention');
    final result = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );
    expect(result.issues, isEmpty, reason: result.issues.join('\n'));
  });

  test('missing tier file fails class 3', () {
    writeFixtureTopic(
      tempRoot,
      'self-attention',
      mutate: (dir) => File(p.join(dir.path, 't4.md')).deleteSync(),
    );
    final result = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );
    expect(
      result.issues,
      contains(
        predicate<ValidationIssue>(
          (i) =>
              i.failureClass == 3 &&
              i.message.contains('missing tier file t4.md'),
        ),
      ),
    );
  });

  test('a genuine prerequisite cycle fails class 2', () {
    writeFixtureTopic(
      tempRoot,
      'loss-functions',
      prerequisites: ['gradients-chain-rule'],
    );
    writeFixtureTopic(
      tempRoot,
      'gradients-chain-rule',
      prerequisites: ['loss-functions'],
    );
    final result = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );
    expect(
      result.issues,
      contains(
        predicate<ValidationIssue>(
          (i) => i.failureClass == 2 && i.message.contains('cycle'),
        ),
      ),
    );
  });

  test('a banned phrase fails class 11', () {
    writeFixtureTopic(
      tempRoot,
      'self-attention',
      mutate: (dir) {
        final t1 = File(p.join(dir.path, 't1.md'));
        t1.writeAsStringSync("${t1.readAsStringSync()}\n\nLet's dive in.");
      },
    );
    final result = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );
    expect(
      result.issues,
      contains(
        predicate<ValidationIssue>(
          (i) => i.failureClass == 11 && i.message.contains('banned phrase'),
        ),
      ),
    );
  });

  test('a dangling prerequisite id (not a real plate) fails class 2, '
      'distinctly from a not-yet-authored one', () {
    writeFixtureTopic(
      tempRoot,
      'self-attention',
      prerequisites: ['not-a-real-topic-id', 'matrices-transformations'],
    );
    final result = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );

    // The typo'd id is a real failure.
    expect(
      result.issues,
      contains(
        predicate<ValidationIssue>(
          (i) =>
              i.failureClass == 2 &&
              i.message.contains('not-a-real-topic-id') &&
              i.message.contains('not a real plate id'),
        ),
      ),
    );
    // A real plate id that just isn't authored yet is NOT a dangling-id
    // failure (docs/TOPICS.md authors out of dependency order on purpose).
    expect(
      result.issues.where(
        (i) =>
            i.failureClass == 2 &&
            i.message.contains('matrices-transformations'),
      ),
      isEmpty,
    );
  });

  test('fewer than 2 misconceptions fails class 6', () {
    writeFixtureTopic(
      tempRoot,
      'self-attention',
      mutate: (dir) {
        final yamlFile = File(p.join(dir.path, 'topic.yaml'));
        final content = yamlFile.readAsStringSync();
        final withoutSecond = content.replaceAll(
          '''
  - id: fixture-misconception-2
    claim: Another claim.
    tempting: Also tempting.
    truth: Also true.
''',
          '',
        );
        yamlFile.writeAsStringSync(withoutSecond);
      },
    );
    final result = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );
    expect(
      result.issues,
      contains(
        predicate<ValidationIssue>(
          (i) =>
              i.failureClass == 6 &&
              i.message.contains('fewer than 2 misconceptions'),
        ),
      ),
    );
  });

  test('a callout anchor missing from its tier fails class 14', () {
    writeFixtureTopic(
      tempRoot,
      'self-attention',
      mutate: (dir) {
        final yamlFile = File(p.join(dir.path, 'topic.yaml'));
        yamlFile.writeAsStringSync(
          yamlFile.readAsStringSync().replaceAll(
            't2#three',
            't2#does-not-exist',
          ),
        );
      },
    );
    final result = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );
    expect(
      result.issues,
      contains(
        predicate<ValidationIssue>(
          (i) => i.failureClass == 14 && i.message.contains('does-not-exist'),
        ),
      ),
    );
  });

  test('word count excludes fenced code and LaTeX', () {
    const markdown = r'''
one two three

```python
def f(x): return x * 2
```

$$ E = mc^2 $$

four five
''';
    expect(countWords(markdown), 5);
  });

  test('tagged release requires id_verified on every source', () {
    writeFixtureTopic(tempRoot, 'self-attention');
    final clean = validateAll(
      tempRoot,
      isTaggedRelease: false,
      labRegistryFile: labRegistryFile,
    );
    expect(clean.issues, isEmpty);

    final released = validateAll(
      tempRoot,
      isTaggedRelease: true,
      labRegistryFile: labRegistryFile,
    );
    expect(
      released.issues,
      contains(
        predicate<ValidationIssue>(
          (i) =>
              i.failureClass == 8 && i.message.contains('id_verified: false'),
        ),
      ),
    );
  });

  test('discoverRegisteredLabIds parses a lab registry file', () {
    final registry = File(p.join(tempRoot.path, 'registry.dart'))
      ..writeAsStringSync('''
final labRegistry = <String, ConceptLab Function()>{
  'attention-heatmap': () => AttentionHeatmapLab(),
  'bpe-workbench': () => BpeWorkbenchLab(),
};
''');
    expect(
      discoverRegisteredLabIds(registry),
      {'attention-heatmap', 'bpe-workbench'},
    );
  });

  test('discoverRegisteredLabIds returns empty for a missing file', () {
    expect(
      discoverRegisteredLabIds(File(p.join(tempRoot.path, 'nope.dart'))),
      isEmpty,
    );
  });
}
