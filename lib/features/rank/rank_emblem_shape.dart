import 'dart:math' as math;
import 'dart:ui';

import 'rank_model.dart';

/// Silueta emblému pro jednotlivý tier.
///
/// Tvar roste s rankem: surový štít → klenot → hvězda → záře.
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
      RankTier.gold => RankWings.feather,
      RankTier.platinum => RankWings.blades,
      RankTier.diamond => RankWings.ice,
      RankTier.master => RankWings.dragon,
      RankTier.grandmaster => RankWings.phoenix,
      RankTier.alpha => RankWings.angelic,
    };

/// Vnitřní znak emblému – roste od chevronů po blesk.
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
      RankTier.gold => RankGlyph.crown,
      RankTier.platinum => RankGlyph.gem,
      RankTier.diamond => RankGlyph.spark,
      RankTier.master => RankGlyph.star,
      RankTier.grandmaster => RankGlyph.starBurst,
      RankTier.alpha => RankGlyph.bolt,
    };

/// Hvězdicové tvary potřebují menší středový medailon, aby nezakryl hroty.
bool isStarShape(RankShape shape) => shape == RankShape.star;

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
    // Iron – surový krystal (kite).
    RankShape.kite => polygon([
        p(0.5, 0.0),
        p(0.82, 0.5),
        p(0.5, 1.0),
        p(0.18, 0.5),
      ]),
    // Bronze – klasický štít s rovnou hlavou.
    RankShape.shield => polygon([
        p(0.16, 0.0),
        p(0.84, 0.0),
        p(0.84, 0.5),
        p(0.5, 0.96),
        p(0.16, 0.5),
      ]),
    // Silver – šestiúhelník.
    RankShape.hexagon => polygon([
        p(0.28, 0.02),
        p(0.72, 0.02),
        p(0.86, 0.5),
        p(0.72, 0.98),
        p(0.28, 0.98),
        p(0.14, 0.5),
      ]),
    // Gold – korunovaný štít se třemi hroty.
    RankShape.crest => polygon([
        p(0.5, 0.0),
        p(0.65, 0.12),
        p(0.8, 0.02),
        p(0.9, 0.22),
        p(0.86, 0.58),
        p(0.5, 0.98),
        p(0.14, 0.58),
        p(0.1, 0.22),
        p(0.2, 0.02),
        p(0.35, 0.12),
      ]),
    // Platinum – štít s vlaštovčím ocasem.
    RankShape.swallowtail => polygon([
        p(0.5, 0.02),
        p(0.9, 0.28),
        p(0.82, 0.72),
        p(0.6, 0.92),
        p(0.5, 0.82),
        p(0.4, 0.92),
        p(0.18, 0.72),
        p(0.1, 0.28),
      ]),
    // Diamond – broušený klenot.
    RankShape.gem => polygon([
        p(0.3, 0.08),
        p(0.7, 0.08),
        p(0.9, 0.34),
        p(0.76, 0.72),
        p(0.5, 0.96),
        p(0.24, 0.72),
        p(0.1, 0.34),
      ]),
    RankShape.star =>
      _star(size, points: 5, innerRatio: 0.5),
    // Grandmaster – korunovaný štít.
    RankShape.crownedCrest => polygon([
        p(0.5, 0.02),
        p(0.62, 0.12),
        p(0.74, 0.02),
        p(0.86, 0.18),
        p(0.9, 0.54),
        p(0.76, 0.8),
        p(0.5, 0.98),
        p(0.24, 0.8),
        p(0.1, 0.54),
        p(0.14, 0.18),
        p(0.26, 0.02),
        p(0.38, 0.12),
      ]),
    // Alpha – nejvyšší štít se třemi hroty.
    RankShape.apexCrest => polygon([
        p(0.5, 0.02),
        p(0.63, 0.12),
        p(0.78, 0.02),
        p(0.9, 0.16),
        p(0.92, 0.48),
        p(0.76, 0.78),
        p(0.5, 0.98),
        p(0.24, 0.78),
        p(0.08, 0.48),
        p(0.1, 0.16),
        p(0.22, 0.02),
        p(0.37, 0.12),
      ]),
  };
}

Path _star(
  Size size, {
  required int points,
  required double innerRatio,
}) {
  final center = size.center(Offset.zero);
  final outer = size.shortestSide / 2 * 0.84;
  final inner = outer * innerRatio;
  final path = Path();

  for (var i = 0; i < points * 2; i++) {
    final radius = i.isEven ? outer : inner;
    final angle = -math.pi / 2 + i * math.pi / points;
    final point = Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }

  return path..close();
}
