import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/src/validator.dart';
import 'fixtures.dart';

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
