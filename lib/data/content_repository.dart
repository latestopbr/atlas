import 'dart:convert';

import 'package:atlas/core/result.dart';
import 'package:atlas/data/content_failure.dart';
import 'package:atlas/domain/content/content_block.dart';
import 'package:atlas/domain/content/content_bundle_version.dart';
import 'package:atlas/domain/content/topic.dart';
import 'package:atlas/domain/content/topic_index_entry.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// Loads `assets/content_bundle.json` and exposes it two ways
/// (docs/ARCHITECTURE.md §5): [index] is built eagerly at load time —
/// cheap, and everything the Map needs. [getTopic] only turns a topic's
/// raw JSON into a full [Topic] (parsing every tier's blocks into
/// widgets-ready form) the first time that topic is actually opened, then
/// caches it.
class ContentRepository {
  ContentRepository._(this._index, this._rawTopics);

  factory ContentRepository.fromJsonString(String jsonString) {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('content bundle root is not an object');
    }
    final schemaVersion = decoded['schemaVersion'] as int?;
    if (schemaVersion != contentBundleSchemaVersion) {
      throw SchemaVersionMismatchException(
        found: schemaVersion,
        expected: contentBundleSchemaVersion,
      );
    }
    final index = (decoded['index'] as List)
        .map((e) => TopicIndexEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    final rawTopics = Map<String, dynamic>.from(
      decoded['topics'] as Map<String, dynamic>,
    );
    return ContentRepository._(index, rawTopics);
  }

  static Future<ContentRepository> loadFromAssets({AssetBundle? bundle}) async {
    final jsonString = await (bundle ?? rootBundle).loadString(
      'assets/content_bundle.json',
    );
    return ContentRepository.fromJsonString(jsonString);
  }

  final List<TopicIndexEntry> _index;
  final Map<String, dynamic> _rawTopics;
  final Map<String, Topic> _cache = {};

  /// Eagerly available; safe to read on every frame of the Map.
  List<TopicIndexEntry> get index => List.unmodifiable(_index);

  Result<Topic, ContentFailure> getTopic(String id) {
    final cached = _cache[id];
    if (cached != null) return Ok(cached);

    final raw = _rawTopics[id];
    if (raw == null) return Err(TopicNotFound(id));

    final topic = _topicFromJson(raw as Map<String, dynamic>);
    _cache[id] = topic;
    return Ok(topic);
  }
}

/// Thrown for a schema-version skew — this is a build-vs-bundle bug, not a
/// recoverable content error, so it's an exception rather than a [Result].
class SchemaVersionMismatchException implements Exception {
  SchemaVersionMismatchException({required this.found, required this.expected});
  final int? found;
  final int expected;
  @override
  String toString() =>
      'SchemaVersionMismatchException: bundle is v$found, expected v$expected';
}

Topic _topicFromJson(Map<String, dynamic> json) {
  final tiersJson = json['tiers'] as Map<String, dynamic>;
  final tiers = <Tier, TierContent>{
    for (final tier in Tier.values)
      tier: _tierContentFromJson(tiersJson[tier.name] as Map<String, dynamic>),
  };

  final plateDiagramJson = json['plateDiagram'] as Map<String, dynamic>;

  return Topic(
    id: json['id'] as String,
    plateNumber: json['plate'] as int,
    family: familyFromId(json['family'] as String),
    title: json['title'] as String,
    line: json['line'] as String,
    card60: json['card60'] as String,
    prerequisites: List<String>.from(json['prerequisites'] as List),
    related: List<String>.from(json['related'] as List),
    tiers: tiers,
    misconceptions: (json['misconceptions'] as List)
        .map((m) => _misconceptionFromJson(m as Map<String, dynamic>))
        .toList(),
    notThis: json['notThis'] as String,
    selfChecks: List<String>.from(json['selfChecks'] as List),
    labIds: List<String>.from(json['labs'] as List),
    sources: json['sources'] == null
        ? const []
        : ((json['sources'] as Map<String, dynamic>)['sources'] as List)
              .map((s) => _sourceFromJson(s as Map<String, dynamic>))
              .toList(),
    plateDiagram: PlateDiagram(
      painterId: plateDiagramJson['painter'] as String,
      callouts: (plateDiagramJson['callouts'] as List)
          .map((c) => _calloutFromJson(c as Map<String, dynamic>))
          .toList(),
    ),
    volatile: json['volatile'] as bool,
    asOf: json['asOf'] as String?,
  );
}

TierContent _tierContentFromJson(Map<String, dynamic> json) => TierContent(
  blocks: (json['blocks'] as List)
      .map((b) => ContentBlock.fromJson(b as Map<String, dynamic>))
      .toList(),
  estimatedMinutes: json['estimatedMinutes'] as int,
);

Misconception _misconceptionFromJson(Map<String, dynamic> json) =>
    Misconception(
      id: json['id'] as String,
      claim: json['claim'] as String,
      tempting: json['tempting'] as String,
      truth: json['truth'] as String,
    );

Source _sourceFromJson(Map<String, dynamic> json) => Source(
  key: json['key'] as String,
  title: json['title'] as String,
  authors: json['authors'] as String,
  year: json['year'] as int,
  venue: json['venue'] as String,
  identifier: json['identifier'] as String,
  idVerified: json['id_verified'] as bool,
  note: json['note'] as String?,
);

Callout _calloutFromJson(Map<String, dynamic> json) => Callout(
  n: json['n'] as int,
  label: json['label'] as String,
  anchor: json['anchor'] as String,
);
