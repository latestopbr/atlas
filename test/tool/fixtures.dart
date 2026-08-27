import 'dart:io';

import 'package:path/path.dart' as p;

/// Writes a minimal-but-schema-valid topic under [root]/[id]/, then applies
/// [mutate] so each test can break exactly one thing. Shared by
/// validate_content_test.dart and bundle_builder_test.dart.
void writeFixtureTopic(
  Directory root,
  String id, {
  List<String> prerequisites = const [],
  int plate = 25,
  void Function(Directory topicDir)? mutate,
}) {
  final dir = Directory(p.join(root.path, id))..createSync(recursive: true);

  File(p.join(dir.path, 'topic.yaml')).writeAsStringSync('''
id: $id
plate: $plate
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
/// lib/labs/registry.dart.
File fakeLabRegistry(Directory tempRoot) =>
    File(p.join(tempRoot.path, '_fake_registry.dart'))..writeAsStringSync('''
final labRegistry = {
  'attention-heatmap': () => throw UnimplementedError(),
};
''');
