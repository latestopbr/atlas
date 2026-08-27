/// The content bundle format version. Bump this and
/// `lib/data/content_repository.dart`'s parsing together whenever the
/// bundle's shape changes; a mismatch at load time is a build-vs-bundle
/// skew bug, not a recoverable content error.
const int contentBundleSchemaVersion = 1;
