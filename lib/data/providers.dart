import 'package:atlas/data/content_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Loads `assets/content_bundle.json` once per app run.
final contentRepositoryProvider = FutureProvider<ContentRepository>((ref) {
  return ContentRepository.loadFromAssets();
});
