import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

/// Type scale from docs/DESIGN_SYSTEM.md §3. Three bundled faces — IBM Plex
/// Sans Condensed (display/labels), Spectral (body), IBM Plex Mono
/// (data/code) — never fetched at runtime; see [GoogleFonts.config] wiring
/// in lib/app/bootstrap.dart.
///
/// `label.family` and `label.micro` are meant to render ALL CAPS; that's a
/// presentation-time `.toUpperCase()` at the call site, not a [TextStyle]
/// property.
class AtlasType {
  const AtlasType({
    required this.displayPlate,
    required this.displaySection,
    required this.labelFamily,
    required this.labelMicro,
    required this.bodyLead,
    required this.body,
    required this.bodySmall,
    required this.data,
    required this.dataSmall,
    required this.code,
  });

  factory AtlasType.standard() => AtlasType(
        // The `google_fonts` package's generated wrapper (pinned at 8.1.0)
        // has no helper for "IBM Plex Sans Condensed" specifically — it
        // covers plain IBM Plex Sans but not the condensed cut, even
        // though the family is real and hosted on Google Fonts. The .ttf
        // files are still bundled from the genuine Google Fonts source
        // (assets/fonts/, declared below); this just references the
        // family name directly instead of going through a generated
        // GoogleFonts.* call.
        displayPlate: const TextStyle(
          fontFamily: 'IBM Plex Sans Condensed',
          fontSize: 32,
          height: 36 / 32,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
        displaySection: const TextStyle(
          fontFamily: 'IBM Plex Sans Condensed',
          fontSize: 22,
          height: 28 / 22,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
        labelFamily: const TextStyle(
          fontFamily: 'IBM Plex Sans Condensed',
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 11 * 0.12,
          decoration: TextDecoration.none,
        ),
        labelMicro: GoogleFonts.ibmPlexMono(
          fontSize: 10,
          height: 12 / 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 10 * 0.10,
          decoration: TextDecoration.none,
        ),
        bodyLead: GoogleFonts.spectral(
          fontSize: 18,
          height: 30 / 18,
          fontWeight: FontWeight.w400,
          decoration: TextDecoration.none,
        ),
        body: GoogleFonts.spectral(
          fontSize: 16,
          height: 28 / 16,
          fontWeight: FontWeight.w400,
          decoration: TextDecoration.none,
        ),
        bodySmall: GoogleFonts.spectral(
          fontSize: 14,
          height: 24 / 14,
          fontWeight: FontWeight.w400,
          decoration: TextDecoration.none,
        ),
        data: GoogleFonts.ibmPlexMono(
          fontSize: 14,
          height: 20 / 14,
          fontWeight: FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
          decoration: TextDecoration.none,
        ),
        dataSmall: GoogleFonts.ibmPlexMono(
          fontSize: 11,
          height: 16 / 11,
          fontWeight: FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
          decoration: TextDecoration.none,
        ),
        code: GoogleFonts.ibmPlexMono(
          fontSize: 13,
          height: 22 / 13,
          fontWeight: FontWeight.w400,
          decoration: TextDecoration.none,
        ),
      );

  /// topic title.
  final TextStyle displayPlate;
  final TextStyle displaySection;

  /// ALL CAPS at the call site; family header / callout labels.
  final TextStyle labelFamily;

  /// ALL CAPS at the call site; callout + axis labels.
  final TextStyle labelMicro;

  /// The line, the 60-second card.
  final TextStyle bodyLead;

  /// Tier text.
  final TextStyle body;

  /// Captions, sources.
  final TextStyle bodySmall;

  /// Readouts, tabular figures on.
  final TextStyle data;

  /// Matrix cells.
  final TextStyle dataSmall;

  /// Code blocks.
  final TextStyle code;

  AtlasType lerp(AtlasType other, double t) => AtlasType(
        displayPlate: TextStyle.lerp(displayPlate, other.displayPlate, t)!,
        displaySection:
            TextStyle.lerp(displaySection, other.displaySection, t)!,
        labelFamily: TextStyle.lerp(labelFamily, other.labelFamily, t)!,
        labelMicro: TextStyle.lerp(labelMicro, other.labelMicro, t)!,
        bodyLead: TextStyle.lerp(bodyLead, other.bodyLead, t)!,
        body: TextStyle.lerp(body, other.body, t)!,
        bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
        data: TextStyle.lerp(data, other.data, t)!,
        dataSmall: TextStyle.lerp(dataSmall, other.dataSmall, t)!,
        code: TextStyle.lerp(code, other.code, t)!,
      );
}
