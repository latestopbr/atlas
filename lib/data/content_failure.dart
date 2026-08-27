import 'package:atlas/core/failure.dart';

sealed class ContentFailure extends Failure {
  const ContentFailure(super.message);
}

class TopicNotFound extends ContentFailure {
  const TopicNotFound(this.topicId)
    : super('No topic with id "$topicId" in the content bundle.');

  final String topicId;
}
