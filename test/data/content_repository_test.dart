import 'dart:convert';
import 'dart:io';

import 'package:atlas/data/content_failure.dart';
import 'package:atlas/data/content_repository.dart';
import 'package:atlas/domain/content/content_block.dart';
import 'package:atlas/domain/content/topic.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/bundle_builder.dart';
import '../tool/fixtures.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this._contents);
  final Map<String, String> _contents;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final value = _contents[key];
    if (value == null) throw FlutterError('Asset not found: $key');
    return value;
  }

  @override
  Future<ByteData> load(String key) async {
    final value = _contents[key];
    if (value == null) throw FlutterError('Asset not found: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(value)));
  }
}

void main() {
  late Directory tempRoot;
  late String bundleJson;

  setUp(() {
    tempRoot = Directory.systemTemp.createTempSync('atlas_repo_test_');
    writeFixtureTopic(tempRoot, 'self-attention');
    bundleJson = jsonEncode(buildBundle(tempRoot));
  });

  tearDown(() {
    tempRoot.deleteSync(recursive: true);
  });

  test('the index is available without parsing any tier body', () {
    final repo = ContentRepository.fromJsonString(bundleJson);
    expect(repo.index, hasLength(1));
    final entry = repo.index.single;
    expect(entry.id, 'self-attention');
    expect(entry.plateNumber, 25);
    expect(entry.family, Family.transformers);
  });

  test('getTopic resolves a full Topic with parsed tier blocks', () {
    final repo = ContentRepository.fromJsonString(bundleJson);
    final result = repo.getTopic('self-attention');
    expect(result.isOk, isTrue);
    final topic = result.valueOrNull!;
    expect(topic.id, 'self-attention');
    expect(topic.tiers[Tier.t2]!.blocks, isNotEmpty);
    expect(
      topic.tiers[Tier.t2]!.blocks.any((b) => b is WorkedDirective),
      isTrue,
    );
    expect(topic.misconceptions, hasLength(2));
    expect(topic.sources, hasLength(2));
  });

  test('getTopic on an unknown id returns TopicNotFound', () {
    final repo = ContentRepository.fromJsonString(bundleJson);
    final result = repo.getTopic('does-not-exist');
    expect(result.isErr, isTrue);
    expect(result.failureOrNull, isA<TopicNotFound>());
  });

  test('getTopic caches — the same id returns the identical instance', () {
    final repo = ContentRepository.fromJsonString(bundleJson);
    final first = repo.getTopic('self-attention').valueOrNull;
    final second = repo.getTopic('self-attention').valueOrNull;
    expect(identical(first, second), isTrue);
  });

  test('a schema version mismatch throws, not a silent Result', () {
    final decoded = jsonDecode(bundleJson) as Map<String, dynamic>;
    decoded['schemaVersion'] = 999;
    expect(
      () => ContentRepository.fromJsonString(jsonEncode(decoded)),
      throwsA(isA<SchemaVersionMismatchException>()),
    );
  });

  test(
    'loadFromAssets reads assets/content_bundle.json via the bundle',
    () async {
      final fakeBundle = _FakeAssetBundle({
        'assets/content_bundle.json': bundleJson,
      });
      final repo = await ContentRepository.loadFromAssets(bundle: fakeBundle);
      expect(repo.index, hasLength(1));
    },
  );
}
