import 'package:atlas/domain/content/topic.dart';

/// One row of the content bundle's eager `index` — everything the Map
/// screen needs without parsing a topic's full tier bodies
/// (docs/ARCHITECTURE.md §5).
class TopicIndexEntry {
  const TopicIndexEntry({
    required this.id,
    required this.plateNumber,
    required this.family,
    required this.title,
    required this.line,
    required this.prerequisites,
    required this.x,
    required this.y,
  });

  factory TopicIndexEntry.fromJson(Map<String, dynamic> json) {
    final coords = json['coords'] as Map<String, dynamic>;
    return TopicIndexEntry(
      id: json['id'] as String,
      plateNumber: json['plate'] as int,
      family: familyFromId(json['family'] as String),
      title: json['title'] as String,
      line: json['line'] as String,
      prerequisites: List<String>.from(json['prerequisites'] as List),
      x: (coords['x'] as num).toDouble(),
      y: (coords['y'] as num).toDouble(),
    );
  }

  final String id;
  final int plateNumber;
  final Family family;
  final String title;
  final String line;
  final List<String> prerequisites;
  final double x;
  final double y;
}
