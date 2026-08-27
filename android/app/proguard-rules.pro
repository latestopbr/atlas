# Flutter's default rules are applied via getDefaultProguardFile("proguard-android-optimize.txt")
# in build.gradle.kts. This file holds additions on top of that default.
#
# Nothing project-specific is needed yet: M0 has no reflection-heavy dependencies
# (no Drift, no json_serializable-generated adapters shipped in a release build path
# that ProGuard would strip incorrectly). Add rules here when a later milestone
# introduces one that needs them, e.g. Drift's generated database classes in M2.
