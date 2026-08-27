import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../topic_registry.dart';

/// One failure instance. `failureClass` matches the numbering in
/// docs/CONTENT_SCHEMA.md §7.
class ValidationIssue {
  ValidationIssue(this.failureClass, this.topicId, this.message);

  final int failureClass;
  final String topicId;
  final String message;

  @override
  String toString() => '[$topicId] class $failureClass: $message';
}

class ParsedTopic {
  ParsedTopic({
    required this.id,
    required this.dirPath,
    required this.topicYaml,
    required this.tierMarkdown,
    required this.checksYaml,
    required this.sourcesYaml,
  });

  final String id;
  final String dirPath;
  final Map<dynamic, dynamic>? topicYaml;
  final Map<String, String?> tierMarkdown;
  final Map<dynamic, dynamic>? checksYaml;
  final Map<dynamic, dynamic>? sourcesYaml;
}

class ValidationResult {
  ValidationResult(this.issues, this.topics);

  final List<ValidationIssue> issues;
  final List<ParsedTopic> topics;

  bool get isClean => issues.isEmpty;
}

/// Phrases from docs/CONTENT_STYLE_GUIDE.md §5, checked case-insensitively
/// as substrings anywhere in a topic's authored text.
const List<String> bannedPhrases = [
  'delve',
  "in today's fast-paced",
  'game-changing',
  'revolutionary',
  'the holy grail',
  'simply put',
  "it's important to note",
  "let's dive in",
  'unleash',
  'harness the power',
  'in a nutshell',
  'at the end of the day',
  'needless to say',
  'as an ai',
];

const List<String> stubPhrases = [
  'todo',
  'tbd',
  'lorem',
  'placeholder',
  'coming soon',
  '[insert',
];

final RegExp _fencedCodeBlock = RegExp(r'```[\s\S]*?```');
final RegExp _displayMath = RegExp(r'\$\$[\s\S]*?\$\$');
final RegExp _inlineMath = RegExp(r'\$[^\n$]+\$');
final RegExp _anchorMarker = RegExp(r'\{#([a-z0-9-]+)\}');
final RegExp _termLink = RegExp(r'\[\[([a-z0-9-]+)(?:\|[^\]]+)?\]\]');
final RegExp _workedBlock = RegExp(r':::\s*worked\b');
final RegExp _headingUnderTheHood = RegExp(
  r'^#{1,6}\s*under the hood',
  multiLine: true,
  caseSensitive: false,
);
final RegExp _essentiallyOpener = RegExp(
  r'(^|[.!?]\s+)Essentially,',
  multiLine: true,
);
final RegExp _thinkOfItLikeThis = RegExp('Think of it like this:');
final RegExp _emoji = RegExp(
  r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{2190}-\u{21FF}\u{2B00}-\u{2BFF}]',
  unicode: true,
);

const List<String> _tierIds = ['t1', 't2', 't3', 't4'];
const Map<String, int> _tierWordFloor = {
  't1': 250,
  't2': 700,
  't3': 900,
  't4': 500,
};

/// Strips fenced code blocks and LaTeX so word-floor counts and banned-word
/// scans only see authored prose, per docs/CONTENT_SCHEMA.md §3.
String stripCodeAndMath(String markdown) => markdown
    .replaceAll(_fencedCodeBlock, ' ')
    .replaceAll(_displayMath, ' ')
    .replaceAll(_inlineMath, ' ');

int countWords(String markdown) {
  final stripped = stripCodeAndMath(markdown);
  final words = stripped
      .split(RegExp(r'\s+'))
      .where((w) => w.trim().isNotEmpty);
  return words.length;
}

Set<String> extractAnchors(String markdown) =>
    _anchorMarker.allMatches(markdown).map((m) => m.group(1)!).toSet();

Set<String> extractTermLinks(String markdown) =>
    _termLink.allMatches(markdown).map((m) => m.group(1)!).toSet();

List<String> findBannedPhrases(String text) {
  final lower = text.toLowerCase();
  final found = <String>[];
  for (final phrase in bannedPhrases) {
    if (lower.contains(phrase)) found.add(phrase);
  }
  if (_headingUnderTheHood.hasMatch(text)) {
    found.add('under the hood (heading)');
  }
  if (_essentiallyOpener.hasMatch(text)) {
    found.add('sentence beginning "Essentially,"');
  }
  final thinkCount = _thinkOfItLikeThis.allMatches(text).length;
  if (thinkCount > 1) {
    found.add('"Think of it like this:" used $thinkCount times (max 1)');
  }
  if (_emoji.hasMatch(text)) found.add('emoji');
  final withoutCode = stripCodeAndMath(
    text,
  ).replaceAll(RegExp('`[^`]*`'), '');
  if (withoutCode.contains('!')) found.add('exclamation mark outside code');
  return found;
}

List<String> findStubMarkers(String text) {
  final lower = text.toLowerCase();
  return [
    for (final s in stubPhrases)
      if (lower.contains(s)) s,
  ];
}

/// Extracts registered lab ids from `lib/labs/registry.dart` by scanning
/// for string-literal map keys, so the validator and the app share one
/// source of truth without a shared package between `tool/` and `lib/`.
Set<String> discoverRegisteredLabIds(File registryFile) {
  if (!registryFile.existsSync()) return {};
  final source = registryFile.readAsStringSync();
  final keyPattern = RegExp(r"'([a-z0-9-]+)':\s*\(\)");
  return keyPattern.allMatches(source).map((m) => m.group(1)!).toSet();
}

ParsedTopic _parseTopicDir(Directory dir) {
  final id = p.basename(dir.path);
  Map<dynamic, dynamic>? readYaml(String name) {
    final file = File(p.join(dir.path, name));
    if (!file.existsSync()) return null;
    final doc = loadYaml(file.readAsStringSync());
    return doc is YamlMap ? doc : null;
  }

  final tierMarkdown = <String, String?>{};
  for (final tier in _tierIds) {
    final file = File(p.join(dir.path, '$tier.md'));
    tierMarkdown[tier] = file.existsSync() ? file.readAsStringSync() : null;
  }

  return ParsedTopic(
    id: id,
    dirPath: dir.path,
    topicYaml: readYaml('topic.yaml'),
    tierMarkdown: tierMarkdown,
    checksYaml: readYaml('checks.yaml'),
    sourcesYaml: readYaml('sources.yaml'),
  );
}

List<Directory> discoverTopicDirs(Directory contentTopicsDir) {
  if (!contentTopicsDir.existsSync()) return [];
  return contentTopicsDir.listSync().whereType<Directory>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

ValidationResult validateAll(
  Directory contentTopicsDir, {
  required bool isTaggedRelease,
  File? labRegistryFile,
}) {
  final issues = <ValidationIssue>[];
  final dirs = discoverTopicDirs(contentTopicsDir);
  final topics = dirs.map(_parseTopicDir).toList();
  final registeredLabIds = discoverRegisteredLabIds(
    labRegistryFile ?? File('lib/labs/registry.dart'),
  );

  final authoredIds = topics.map((t) => t.id).toSet();
  final seenPlates = <int, List<String>>{};
  final seenMisconceptionIds = <String, List<String>>{};
  final seenCheckIds = <String, List<String>>{};

  for (final topic in topics) {
    _validateTopic(
      topic,
      issues,
      authoredIds: authoredIds,
      registeredLabIds: registeredLabIds,
      isTaggedRelease: isTaggedRelease,
    );

    final dirId = topic.id;
    if (dirId != topic.topicYaml?['id']) {
      issues.add(
        ValidationIssue(
          1,
          dirId,
          'directory name "$dirId" does not match topic.yaml id '
          '"${topic.topicYaml?['id']}"',
        ),
      );
    }

    final plate = topic.topicYaml?['plate'];
    if (plate is int) {
      seenPlates.putIfAbsent(plate, () => []).add(dirId);
    }

    final misconceptions = topic.topicYaml?['misconceptions'];
    if (misconceptions is YamlList) {
      for (final m in misconceptions) {
        final mid = m is YamlMap ? m['id'] as String? : null;
        if (mid != null) {
          seenMisconceptionIds.putIfAbsent(mid, () => []).add(dirId);
        }
      }
    }

    final checkItems = topic.checksYaml?['items'];
    if (checkItems is YamlList) {
      for (final c in checkItems) {
        final cid = c is YamlMap ? c['id'] as String? : null;
        if (cid != null) {
          seenCheckIds.putIfAbsent(cid, () => []).add(dirId);
        }
      }
    }
  }

  // Class 13: duplicates, app-wide.
  for (final entry in seenPlates.entries) {
    if (entry.value.length > 1) {
      issues.add(
        ValidationIssue(
          13,
          entry.value.join(','),
          'duplicate plate number ${entry.key}',
        ),
      );
    }
  }
  final idCounts = <String, int>{};
  for (final t in topics) {
    idCounts[t.id] = (idCounts[t.id] ?? 0) + 1;
  }
  idCounts.forEach((id, count) {
    if (count > 1) {
      issues.add(
        ValidationIssue(13, id, 'duplicate topic id ($count occurrences)'),
      );
    }
  });
  seenMisconceptionIds.forEach((mid, owners) {
    if (owners.length > 1) {
      issues.add(
        ValidationIssue(
          13,
          owners.join(','),
          'duplicate misconception id "$mid"',
        ),
      );
    }
  });
  seenCheckIds.forEach((cid, owners) {
    if (owners.length > 1) {
      issues.add(
        ValidationIssue(13, owners.join(','), 'duplicate check id "$cid"'),
      );
    }
  });

  // Class 2: prerequisite cycle, over the authored subgraph only.
  _checkCycles(topics, issues);

  return ValidationResult(issues, topics);
}

void _checkCycles(List<ParsedTopic> topics, List<ValidationIssue> issues) {
  final byId = {for (final t in topics) t.id: t};
  final visiting = <String>{};
  final visited = <String>{};

  void visit(String id, List<String> path) {
    if (visited.contains(id)) return;
    if (visiting.contains(id)) {
      issues.add(
        ValidationIssue(
          2,
          id,
          'prerequisite cycle: ${[...path, id].join(' -> ')}',
        ),
      );
      return;
    }
    final topic = byId[id];
    if (topic == null) {
      return; // not authored — edge already validated separately.
    }
    visiting.add(id);
    final prereqs = topic.topicYaml?['prerequisites'];
    if (prereqs is YamlList) {
      for (final prereq in prereqs) {
        visit(prereq as String, [...path, id]);
      }
    }
    visiting.remove(id);
    visited.add(id);
  }

  for (final t in topics) {
    visit(t.id, []);
  }
}

void _validateTopic(
  ParsedTopic topic,
  List<ValidationIssue> issues, {
  required Set<String> authoredIds,
  required Set<String> registeredLabIds,
  required bool isTaggedRelease,
}) {
  final id = topic.id;
  final topicYaml = topic.topicYaml;

  if (topicYaml == null) {
    issues.add(ValidationIssue(1, id, 'topic.yaml missing or not a mapping'));
    return;
  }

  // Class 1 (partial): required top-level fields present.
  for (final field in const [
    'id',
    'plate',
    'family',
    'title',
    'line',
    'card60',
    'prerequisites',
    'labs',
    'plate_diagram',
    'misconceptions',
    'not_this',
    'self_checks',
    'volatile',
  ]) {
    if (!topicYaml.containsKey(field)) {
      issues.add(
        ValidationIssue(1, id, 'topic.yaml missing required field "$field"'),
      );
    }
  }

  final line = topicYaml['line'] as String?;
  if (line != null && line.split(RegExp(r'\s+')).length > 25) {
    issues.add(ValidationIssue(1, id, 'line exceeds 25 words'));
  }

  // Class 2: dangling prerequisite/related ids (against the master registry,
  // not against what's authored yet — see docs/TOPICS.md build order).
  for (final field in const ['prerequisites', 'related']) {
    final list = topicYaml[field];
    if (list is YamlList) {
      for (final refId in list) {
        if (!topicRegistryIds.contains(refId)) {
          issues.add(
            ValidationIssue(
              2,
              id,
              'dangling $field id "$refId" — not a real plate id',
            ),
          );
        }
      }
    }
  }
  final prereqs = topicYaml['prerequisites'];
  if (prereqs is YamlList && prereqs.length > 4) {
    issues.add(ValidationIssue(1, id, 'more than 4 prerequisites'));
  }

  // Class 3: tier files present and at/above their word floor.
  var hasWorkedBlock = false;
  for (final tier in _tierIds) {
    final body = topic.tierMarkdown[tier];
    if (body == null) {
      issues.add(ValidationIssue(3, id, 'missing tier file $tier.md'));
      continue;
    }
    final words = countWords(body);
    final floor = _tierWordFloor[tier]!;
    if (words < floor) {
      issues.add(
        ValidationIssue(
          3,
          id,
          '$tier.md is $words words, below the $floor floor',
        ),
      );
    }
    if ((tier == 't2' || tier == 't3') && _workedBlock.hasMatch(body)) {
      hasWorkedBlock = true;
    }
    final phrases = findBannedPhrases(body);
    for (final phrase in phrases) {
      issues.add(
        ValidationIssue(11, id, '$tier.md contains banned phrase: $phrase'),
      );
    }
    final stubs = findStubMarkers(body);
    for (final s in stubs) {
      issues.add(ValidationIssue(12, id, '$tier.md contains stub marker: $s'));
    }
  }
  // Class 10: worked block required in T2 or T3.
  if (topic.tierMarkdown['t2'] != null && topic.tierMarkdown['t3'] != null) {
    if (!hasWorkedBlock) {
      issues.add(
        ValidationIssue(10, id, 'no ::: worked block in t2.md or t3.md'),
      );
    }
  }

  // Class 4: labs — at least one, each registered.
  final labs = topicYaml['labs'];
  if (labs is! YamlList || labs.isEmpty) {
    issues.add(
      ValidationIssue(4, id, 'no labs declared (every topic needs >= 1)'),
    );
  } else {
    for (final labId in labs) {
      if (!registeredLabIds.contains(labId)) {
        issues.add(
          ValidationIssue(
            4,
            id,
            'lab "$labId" is not registered in lib/labs/registry.dart',
          ),
        );
      }
    }
  }

  // Class 5: [[term]] links resolve to a real plate id (Batch 3 exception —
  // see docs/TOPICS.md — extended to M0's single-topic pilot: unauthored is
  // fine, non-existent is not).
  for (final tier in _tierIds) {
    final body = topic.tierMarkdown[tier];
    if (body == null) continue;
    for (final termId in extractTermLinks(body)) {
      if (!topicRegistryIds.contains(termId)) {
        issues.add(
          ValidationIssue(
            5,
            id,
            '$tier.md: [[$termId]] is not a real plate id',
          ),
        );
      }
    }
  }

  // Class 6: misconceptions.
  final misconceptions = topicYaml['misconceptions'];
  final misconceptionIds = <String>{};
  if (misconceptions is! YamlList || misconceptions.length < 2) {
    issues.add(ValidationIssue(6, id, 'fewer than 2 misconceptions'));
  } else {
    for (final m in misconceptions) {
      if (m is YamlMap) {
        for (final field in const ['id', 'claim', 'tempting', 'truth']) {
          if (!m.containsKey(field)) {
            issues.add(
              ValidationIssue(6, id, 'misconception missing field "$field"'),
            );
          }
        }
        final mid = m['id'];
        if (mid is String) misconceptionIds.add(mid);
      }
    }
  }

  // self_checks: exactly 3.
  final selfChecks = topicYaml['self_checks'];
  if (selfChecks is! YamlList || selfChecks.length != 3) {
    issues.add(
      ValidationIssue(1, id, 'self_checks must have exactly 3 entries'),
    );
  }

  // Class 9: volatile requires as_of.
  final volatile = topicYaml['volatile'];
  if (volatile == true && topicYaml['as_of'] == null) {
    issues.add(ValidationIssue(9, id, 'volatile: true without as_of'));
  }

  // Class 14: callout anchors exist in their referenced tier.
  final plateDiagram = topicYaml['plate_diagram'];
  if (plateDiagram is YamlMap) {
    final callouts = plateDiagram['callouts'];
    if (callouts is! YamlList || callouts.length < 3 || callouts.length > 6) {
      issues.add(
        ValidationIssue(1, id, 'plate_diagram.callouts must have 3-6 entries'),
      );
    } else {
      for (final c in callouts) {
        if (c is! YamlMap) continue;
        final anchor = c['anchor'] as String?;
        if (anchor == null || !anchor.contains('#')) {
          issues.add(ValidationIssue(14, id, 'callout has no valid anchor'));
          continue;
        }
        final parts = anchor.split('#');
        final tier = parts[0];
        final anchorId = parts[1];
        final body = topic.tierMarkdown[tier];
        if (body == null || !extractAnchors(body).contains(anchorId)) {
          issues.add(
            ValidationIssue(
              14,
              id,
              'callout anchor "$anchor" does not exist in $tier.md',
            ),
          );
        }
      }
    }
  }

  // Class 7: checks.yaml.
  final checksYaml = topic.checksYaml;
  if (checksYaml == null) {
    issues.add(ValidationIssue(7, id, 'checks.yaml missing'));
  } else {
    final items = checksYaml['items'];
    if (items is! YamlList) {
      issues.add(ValidationIssue(7, id, 'checks.yaml has no items list'));
    } else {
      if (items.length < 6 || items.length > 10) {
        issues.add(
          ValidationIssue(
            7,
            id,
            'checks.yaml has ${items.length} items, needs 6-10',
          ),
        );
      }
      final selectOneCount = items
          .where((i) => i is YamlMap && i['type'] == 'select_one')
          .length;
      if (items.isNotEmpty && selectOneCount / items.length > 0.4) {
        issues.add(
          ValidationIssue(7, id, 'select_one is more than 40% of checks'),
        );
      }
      final hasLabChallenge = items.any(
        (i) => i is YamlMap && i['type'] == 'lab_challenge',
      );
      if (!hasLabChallenge) {
        issues.add(ValidationIssue(7, id, 'no lab_challenge item'));
      }
      for (final item in items) {
        if (item is! YamlMap) continue;
        final misconceptionRef = item['misconception'];
        if (misconceptionRef is String &&
            !misconceptionIds.contains(misconceptionRef)) {
          issues.add(
            ValidationIssue(
              6,
              id,
              'check "${item['id']}" references unknown misconception '
              '"$misconceptionRef"',
            ),
          );
        }
        final options = item['options'];
        if (options is YamlList) {
          for (final o in options) {
            if (o is! YamlMap) continue;
            final oMis = o['misconception'];
            if (oMis is String && !misconceptionIds.contains(oMis)) {
              issues.add(
                ValidationIssue(
                  6,
                  id,
                  'check "${item['id']}" option references unknown '
                  'misconception "$oMis"',
                ),
              );
            }
          }
        }
        final stubs = findStubMarkers('${item['prompt']} ${item['explain']}');
        for (final s in stubs) {
          issues.add(
            ValidationIssue(12, id, 'checks.yaml contains stub marker: $s'),
          );
        }
      }
    }
  }

  // Class 8: sources.yaml.
  final sourcesYaml = topic.sourcesYaml;
  if (sourcesYaml == null) {
    issues.add(ValidationIssue(8, id, 'sources.yaml missing'));
  } else {
    final sources = sourcesYaml['sources'];
    if (sources is! YamlList || sources.length < 2) {
      issues.add(ValidationIssue(8, id, 'fewer than 2 sources'));
    } else if (isTaggedRelease) {
      for (final s in sources) {
        if (s is YamlMap && s['id_verified'] != true) {
          issues.add(
            ValidationIssue(
              8,
              id,
              'source "${s['key']}" is id_verified: false at release',
            ),
          );
        }
      }
    }
  }
}
