import 'dart:ui';

import 'rank_model.dart';

/// Silueta emblému pro jednotlivý tier.
///
/// Tvary vycházejí z referenčního rank žebříčku: surové štíty,
/// broušené klenoty, korunované erby a na vrcholu okřídlený apex.
enum RankShape {
  kite,
  shield,
  hexagon,
  crest,
  swallowtail,
  gem,
  star,
  crownedCrest,
  apexCrest,
}

RankShape rankShapeFor(RankTier tier) => switch (tier) {
      RankTier.iron => RankShape.kite,
      RankTier.bronze => RankShape.shield,
      RankTier.silver => RankShape.hexagon,
      RankTier.gold => RankShape.crest,
      RankTier.platinum => RankShape.swallowtail,
      RankTier.diamond => RankShape.gem,
      RankTier.master => RankShape.star,
      RankTier.grandmaster => RankShape.crownedCrest,
      RankTier.alpha => RankShape.apexCrest,
    };

/// Křídla a ozdoby, které se kreslí za tělem emblému.
enum RankWings {
  none,
  fins,
  edges,
  feather,
  goldFeather,
  blades,
  ice,
  dragon,
  phoenix,
  angelic,
}

RankWings rankWingsFor(RankTier tier) => switch (tier) {
      RankTier.iron => RankWings.fins,
      RankTier.bronze => RankWings.edges,
      RankTier.silver => RankWings.feather,
      RankTier.gold => RankWings.goldFeather,
      RankTier.platinum => RankWings.blades,
      RankTier.diamond => RankWings.ice,
      RankTier.master => RankWings.dragon,
      RankTier.grandmaster => RankWings.phoenix,
      RankTier.alpha => RankWings.angelic,
    };

/// Vnitřní znak nižších ranků. Od Gold výš kreslí emblém drahokam.
enum RankGlyph {
  chevron1,
  chevron2,
  chevron3,
  crown,
  gem,
  spark,
  star,
  starBurst,
  bolt,
}

RankGlyph rankGlyphFor(RankTier tier) => switch (tier) {
      RankTier.iron => RankGlyph.chevron1,
      RankTier.bronze => RankGlyph.chevron2,
      RankTier.silver => RankGlyph.chevron3,
      RankTier.gold => RankGlyph.gem,
      RankTier.platinum => RankGlyph.gem,
      RankTier.diamond => RankGlyph.spark,
      RankTier.master => RankGlyph.star,
      RankTier.grandmaster => RankGlyph.starBurst,
      RankTier.alpha => RankGlyph.bolt,
    };

/// Vrátí obrys emblému v souřadnicích předaného čtverce.
Path rankShapePath(RankShape shape, Size size) {
  final w = size.width;
  final h = size.height;
  Offset p(double x, double y) => Offset(x * w, y * h);

  Path polygon(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  return switch (shape) {
    // Iron – masivní štít s prolomeným hřebenem.
    RankShape.kite => polygon([
        p(0.5, 0.02),
        p(0.66, 0.07),
        p(0.84, 0.02),
        p(0.94, 0.18),
        p(0.92, 0.5),
        p(0.78, 0.8),
        p(0.5, 1.0),
        p(0.22, 0.8),
        p(0.08, 0.5),
        p(0.06, 0.18),
        p(0.16, 0.02),
        p(0.34, 0.07),
      ]),
    // Bronze – klasický štít s rovnou hlavou.
    RankShape.shield => polygon([
        p(0.14, 0.0),
        p(0.86, 0.0),
        p(0.94, 0.28),
        p(0.86, 0.66),
        p(0.5, 1.0),
        p(0.14, 0.66),
        p(0.06, 0.28),
      ]),
    // Silver – broušený kosočtverec s postranními hroty.
    RankShape.hexagon => polygon([
        p(0.5, 0.0),
        p(0.6, 0.16),
        p(0.78, 0.26),
        p(0.66, 0.44),
        p(0.5, 1.0),
        p(0.34, 0.44),
        p(0.22, 0.26),
        p(0.4, 0.16),
      ]),
    // Gold – zdobený štít se třemi hroty.
    RankShape.crest => polygon([
        p(0.5, 0.0),
        p(0.63, 0.12),
        p(0.78, 0.0),
        p(0.92, 0.14),
        p(0.88, 0.5),
        p(0.78, 0.8),
        p(0.5, 1.0),
        p(0.22, 0.8),
        p(0.12, 0.5),
        p(0.08, 0.14),
        p(0.22, 0.0),
        p(0.37, 0.12),
      ]),
    // Platinum – korunový hřeben s prostředním hrotem.
    RankShape.swallowtail => polygon([
        p(0.5, 0.0),
        p(0.58, 0.16),
        p(0.69, 0.06),
        p(0.72, 0.28),
        p(0.9, 0.24),
        p(0.8, 0.48),
        p(0.86, 0.62),
        p(0.62, 0.68),
        p(0.5, 0.92),
        p(0.38, 0.68),
        p(0.14, 0.62),
        p(0.2, 0.48),
        p(0.1, 0.24),
        p(0.28, 0.28),
        p(0.31, 0.06),
        p(0.42, 0.16),
      ]),
    // Diamond – fazetovaný krystal.
    RankShape.gem => polygon([
        p(0.5, 0.0),
        p(0.79, 0.17),
        p(0.92, 0.44),
        p(0.75, 0.74),
        p(0.5, 1.0),
        p(0.25, 0.74),
        p(0.08, 0.44),
        p(0.21, 0.17),
      ]),
    // Master – erb s rohy a postranními hroty.
    RankShape.star => polygon([
        p(0.5, 0.0),
        p(0.61, 0.1),
        p(0.72, 0.0),
        p(0.77, 0.2),
        p(0.93, 0.3),
        p(0.79, 0.48),
        p(0.84, 0.7),
        p(0.62, 0.68),
        p(0.5, 0.92),
        p(0.38, 0.68),
        p(0.16, 0.7),
        p(0.21, 0.48),
        p(0.07, 0.3),
        p(0.23, 0.2),
        p(0.28, 0.0),
        p(0.39, 0.1),
      ]),
    // Grandmaster – plamenný erb s rohy.
    RankShape.crownedCrest => polygon([
        p(0.5, 0.0),
        p(0.6, 0.1),
        p(0.7, 0.0),
        p(0.76, 0.16),
        p(0.92, 0.08),
        p(0.88, 0.3),
        p(0.99, 0.42),
        p(0.82, 0.54),
        p(0.85, 0.74),
        p(0.64, 0.7),
        p(0.5, 0.95),
        p(0.36, 0.7),
        p(0.15, 0.74),
        p(0.18, 0.54),
        p(0.01, 0.42),
        p(0.12, 0.3),
        p(0.08, 0.08),
        p(0.24, 0.16),
        p(0.3, 0.0),
        p(0.4, 0.1),
      ]),
    // Alpha – okřídlený štít s korunními hroty.
    RankShape.apexCrest => polygon([
        p(0.5, 0.0),
        p(0.62, 0.12),
        p(0.75, 0.0),
        p(0.83, 0.2),
        p(0.98, 0.3),
        p(0.84, 0.48),
        p(0.9, 0.68),
        p(0.68, 0.71),
        p(0.5, 0.97),
        p(0.32, 0.71),
        p(0.1, 0.68),
        p(0.16, 0.48),
        p(0.02, 0.3),
        p(0.17, 0.2),
        p(0.25, 0.0),
        p(0.38, 0.12),
      ]),
  };
}
