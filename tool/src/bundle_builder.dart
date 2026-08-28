import 'dart:convert';
import 'dart:io';

import 'package:atlas/domain/content/content_bundle_version.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'markdown_parser.dart';
import 'validator.dart' show discoverTopicDirs;

/// Builds the runtime content bundle from `content/topics/`
/// (docs/ARCHITECTURE.md §5): an eager `index` (id/plate/title/family/
/// line/prerequisites/coords — everything the Map needs) plus a `topics`
/// map keyed by id, each value the full topic (tiers already parsed to
/// AST, so the app never runs a markdown parser at runtime).
///
/// Coordinates are `{x: 0, y: 0}` placeholders for every topic — a real
/// `tool/layout_graph.dart` force-directed pass is M2 work (docs/ROADMAP.md
/// "full DAG map with... committed coordinates"); with a single M0 topic
/// there is no graph to lay out yet.
///
/// The bundle ships as plain JSON, not gzip-compressed, despite
/// docs/ARCHITECTURE.md §5 saying "gzip-compressed": Android's own APK
/// packaging already deflate-compresses asset files, and hand-rolling a
/// second compression layer would mean writing (and trusting) a custom
/// gunzip step in the runtime asset loader for a single-topic bundle that
/// is a few tens of KB. Revisit once the bundle holds all 50 topics and
/// cold-start/size numbers (docs/ROADMAP.md M1 exit criteria) say it's
/// worth the complexity.
Map<String, dynamic> buildBundle(Directory contentTopicsDir) {
  final dirs = discoverTopicDirs(contentTopicsDir);
  final index = <Map<String, dynamic>>[];
  final topics = <String, dynamic>{};

  for (final dir in dirs) {
    final topicYamlFile = File(p.join(dir.path, 'topic.yaml'));
    if (!topicYamlFile.existsSync()) continue;
    final topicYaml = loadYaml(topicYamlFile.readAsStringSync()) as YamlMap;

    final id = topicYaml['id'] as String;
    final tiers = <String, dynamic>{};
    for (final tier in const ['t1', 't2', 't3', 't4']) {
      final file = File(p.join(dir.path, '$tier.md'));
      final blocks = parseMarkdown(file.readAsStringSync());
      final estMinutes = (topicYaml['est_minutes'] as YamlMap)[tier] as int;
      tiers[tier] = {
        'blocks': blocks.map((b) => b.toJson()).toList(),
        'estimatedMinutes': estMinutes,
      };
    }

    final checksFile = File(p.join(dir.path, 'checks.yaml'));
    final sourcesFile = File(p.join(dir.path, 'sources.yaml'));
    final checksYaml = checksFile.existsSync()
        ? loadYaml(checksFile.readAsStringSync())
        : null;
    final sourcesYaml = sourcesFile.existsSync()
        ? loadYaml(sourcesFile.readAsStringSync())
        : null;

    final topicJson = <String, dynamic>{
      'id': id,
      'plate': topicYaml['plate'],
      'family': topicYaml['family'],
      'title': topicYaml['title'],
      'line': topicYaml['line'],
      'card60': topicYaml['card60'],
      'prerequisites': List<String>.from(
        topicYaml['prerequisites'] as YamlList,
      ),
      'related': List<String>.from((topicYaml['related'] as YamlList?) ?? []),
      'labs': List<String>.from(topicYaml['labs'] as YamlList),
      'plateDiagram': _yamlToJson(topicYaml['plate_diagram']),
      'misconceptions': _yamlToJson(topicYaml['misconceptions']),
      'notThis': topicYaml['not_this'],
      'selfChecks': List<String>.from(topicYaml['self_checks'] as YamlList),
      'volatile': topicYaml['volatile'],
      'asOf': topicYaml['as_of'],
      'tiers': tiers,
      'checks': checksYaml == null ? null : _yamlToJson(checksYaml),
      'sources': sourcesYaml == null ? null : _yamlToJson(sourcesYaml),
    };
    topics[id] = topicJson;

    index.add({
      'id': id,
      'plate': topicYaml['plate'],
      'title': topicYaml['title'],
      'family': topicYaml['family'],
      'line': topicYaml['line'],
      'prerequisites': List<String>.from(
        topicYaml['prerequisites'] as YamlList,
      ),
      'coords': {'x': 0, 'y': 0},
    });
  }

  index.sort((a, b) => (a['plate'] as int).compareTo(b['plate'] as int));

  return {
    'schemaVersion': contentBundleSchemaVersion,
    'index': index,
    'topics': topics,
  };
}

/// Recursively converts `package:yaml` node types (YamlMap/YamlList) into
/// plain `Map`/`List` so `jsonEncode` accepts them.
dynamic _yamlToJson(dynamic node) {
  if (node is YamlMap) {
    return {
      for (final entry in node.entries)
        entry.key.toString(): _yamlToJson(entry.value),
    };
  }
  if (node is YamlList) {
    return node.map(_yamlToJson).toList();
  }
  return node;
}

void writeBundle(Map<String, dynamic> bundle, File outputFile) {
  outputFile.parent.createSync(recursive: true);
  outputFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(bundle),
  );
}
