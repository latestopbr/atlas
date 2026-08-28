import 'package:atlas/domain/content/content_block.dart';

enum Family {
  foundations,
  classical,
  neural,
  transformers,
  training,
  systems,
  frontier,
}

enum Tier { t1, t2, t3, t4 }

Family familyFromId(String id) => Family.values.firstWhere(
  (f) => f.name == id,
  orElse: () => throw FormatException('Unknown family "$id"'),
);

class Misconception {
  const Misconception({
    required this.id,
    required this.claim,
    required this.tempting,
    required this.truth,
  });

  final String id;
  final String claim;
  final String tempting;
  final String truth;
}

class Source {
  const Source({
    required this.key,
    required this.title,
    required this.authors,
    required this.year,
    required this.venue,
    required this.identifier,
    required this.idVerified,
    this.note,
  });

  final String key;
  final String title;
  final String authors;
  final int year;
  final String venue;
  final String identifier;
  final bool idVerified;
  final String? note;
}

/// One numbered callout on the plate diagram.
class Callout {
  const Callout({required this.n, required this.label, required this.anchor});

  final int n;
  final String label;

  /// `<tier>#<anchor-id>`, e.g. `t2#queries` — the scroll target when tapped.
  final String anchor;
}

class PlateDiagram {
  const PlateDiagram({required this.painterId, required this.callouts});

  final String painterId;
  final List<Callout> callouts;
}

/// One depth tier's authored body, pre-parsed into blocks at build time.
class TierContent {
  const TierContent({required this.blocks, required this.estimatedMinutes});

  final List<ContentBlock> blocks;
  final int estimatedMinutes;
}

/// One plate — the full domain model for a topic, assembled from
/// `topic.yaml` + the four tier markdown files by `tool/build_bundle.dart`.
/// Pure Dart: no Flutter import anywhere in this file or its dependencies.
class Topic {
  const Topic({
    required this.id,
    required this.plateNumber,
    required this.family,
    required this.title,
    required this.line,
    required this.card60,
    required this.prerequisites,
    required this.related,
    required this.tiers,
    required this.misconceptions,
    required this.notThis,
    required this.selfChecks,
    required this.labIds,
    required this.sources,
    required this.plateDiagram,
    required this.volatile,
    this.asOf,
  }) : assert(selfChecks.length == 3, 'selfChecks must have exactly 3 entries');

  final String id;
  final int plateNumber;
  final Family family;
  final String title;
  final String line;
  final String card60;
  final List<String> prerequisites;
  final List<String> related;
  final Map<Tier, TierContent> tiers;
  final List<Misconception> misconceptions;
  final String notThis;
  final List<String> selfChecks;
  final List<String> labIds;
  final List<Source> sources;
  final PlateDiagram plateDiagram;
  final bool volatile;
  final String? asOf;
}
