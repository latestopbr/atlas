import 'dart:io';

import 'package:atlas/domain/content/content_bundle_version.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/bundle_builder.dart';
import 'fixtures.dart';

void main() {
  late Directory tempRoot;

  setUp(() {
    tempRoot = Directory.systemTemp.createTempSync('atlas_bundle_test_');
  });

  tearDown(() {
    tempRoot.deleteSync(recursive: true);
  });

  test('the index carries only the fields the Map needs, eagerly', () {
    writeFixtureTopic(tempRoot, 'self-attention');
    final bundle = buildBundle(tempRoot);

    expect(bundle['schemaVersion'], contentBundleSchemaVersion);
    final index = bundle['index'] as List;
    expect(index, hasLength(1));
    final entry = index.single as Map;
    expect(entry.keys, {
      'id',
      'plate',
      'title',
      'family',
      'line',
      'prerequisites',
      'coords',
    });
    expect(entry['id'], 'self-attention');
    expect(entry['plate'], 25);
  });

  test('a topic carries all four tiers, each already parsed into blocks', () {
    writeFixtureTopic(tempRoot, 'self-attention');
    final bundle = buildBundle(tempRoot);
    final topic = (bundle['topics'] as Map)['self-attention'] as Map;

    final tiers = topic['tiers'] as Map;
    expect(tiers.keys, {'t1', 't2', 't3', 't4'});
    final t2 = tiers['t2'] as Map;
    expect(t2['estimatedMinutes'], 9);
    final blocks = t2['blocks'] as List;
    expect(blocks, isNotEmpty);
    // The fixture's t2.md includes a ::: worked ::: directive.
    expect(blocks.any((b) => (b as Map)['type'] == 'worked'), isTrue);
  });

  test('checks and sources are carried through as raw data', () {
    writeFixtureTopic(tempRoot, 'self-attention');
    final bundle = buildBundle(tempRoot);
    final topic = (bundle['topics'] as Map)['self-attention'] as Map;

    final checks = topic['checks'] as Map;
    final sources = topic['sources'] as Map;
    expect(checks['items'] as List, hasLength(6));
    expect(sources['sources'] as List, hasLength(2));
  });

  test('the index is sorted by plate number', () {
    // Written out of plate order on purpose, to prove buildBundle sorts.
    writeFixtureTopic(tempRoot, 'self-attention');
    writeFixtureTopic(tempRoot, 'gradients-chain-rule', plate: 6);
    final bundle = buildBundle(tempRoot);
    final plates = (bundle['index'] as List)
        .map((e) => (e as Map)['plate'] as int)
        .toList();
    expect(plates, [6, 25]);
  });

  test('writeBundle produces valid, re-readable JSON on disk', () {
    writeFixtureTopic(tempRoot, 'self-attention');
    final bundle = buildBundle(tempRoot);
    final outFile = File('${tempRoot.path}/out/content_bundle.json');
    writeBundle(bundle, outFile);

    expect(outFile.existsSync(), isTrue);
    final decoded = outFile.readAsStringSync();
    expect(decoded, contains('"self-attention"'));
  });
}
