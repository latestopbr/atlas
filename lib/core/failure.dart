import 'package:equatable/equatable.dart';

/// Base type for expected failure conditions surfaced by `core`-and-above
/// layers. A [Failure] is for outcomes callers are expected to branch on
/// (a topic id that isn't in the bundle, a bundle whose schema version this
/// build can't read) — not a substitute for exceptions on programmer errors.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => message;
}
