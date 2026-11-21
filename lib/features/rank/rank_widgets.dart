import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'rank_emblem_shape.dart';
import 'rank_model.dart';

/// Emblém jednoho ranku.
///
/// Každý tier má vlastní siluetu (krystal, štít, hranol, korunu, klenot,
/// hvězdu, záři), kovový gradient, vnitřní medailon a vlastní malovaný znak.
/// Pokud se předá [glyph], přidá se do spodního rohu ještě římská divize
/// (u Alphay řecké α).
class RankEmblem extends StatelessWidget {
  const RankEmblem({
    super.key,
    this.tier,
    this.size = 44,
    this.glyph,
    this.division = 3,
    this.active = false,
  });

  final RankTier? tier;
  final double size;
  final String? glyph;

  /// 1–3. Podle divize rostou křídla a síla záře.
  final int division;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final value = tier;

    if (value == null) {
      return SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.outline, width: 1.5),
          ),
          child: Center(
            child: Text(
              '—',
              style: TextStyle(
                fontSize: size * 0.32,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    final hasGlyph = glyph != null;
    final iconColor =
        value == RankTier.alpha ? Colors.white : value.accent;
    final showChip = hasGlyph && size >= 56;

    Widget buildEmblem(double sheen) => Semantics(
          label: '${value.label} emblem',
          child: SizedBox(
            key: ValueKey('rank-emblem-${value.name}'),
            width: size,
            height: size,
            child: CustomPaint(
              painter: _RankEmblemPainter(
                tier: value,
                active: active,
                hasGlyph: hasGlyph,
                division: division.clamp(1, 3),
              ),
              foregroundPainter: active && sheen > 0 && sheen < 1
                  ? _EmblemSheenPainter(tier: value, progress: sheen)
                  : null,
              child: showChip
                  ? Align(
                      alignment: const Alignment(0, 0.84),
                      child: Container(
                        constraints: BoxConstraints(
                          minWidth: size * 0.28,
                          maxWidth: size * 0.54,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: size * 0.05,
                          vertical: size * 0.016,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(size),
                          color: AppTheme.bg,
                          border: Border.all(
                            color: iconColor.withValues(alpha: 0.9),
                            width: size * 0.011,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.55),
                              blurRadius: size * 0.06,
                            ),
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            glyph!,
                            style: TextStyle(
                              fontSize: size * 0.105,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: size * 0.004,
                              color: iconColor,
                            ),
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        );

    if (!active) return buildEmblem(0);

    // Jednorázový lesk při zobrazení – odznak se na chvíli rozsvítí.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOutCubic,
      builder: (_, sheen, _) => buildEmblem(sheen),
    );
  }
}

class _EmblemSheenPainter extends CustomPainter {
  _EmblemSheenPainter({required this.tier, required this.progress});

  final RankTier tier;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final pad = s * 0.055;
    final innerSize = Size(size.width - pad * 2, size.height - pad * 2);
    final body = rankShapePath(rankShapeFor(tier), innerSize);

    canvas.save();
    canvas.translate(pad, pad);
    canvas.clipPath(body);
    canvas.translate(innerSize.width / 2, innerSize.height / 2);
    canvas.rotate(-0.6);

    final travel = innerSize.width * 2.2;
    final rect = Rect.fromCenter(
      center: Offset(-travel / 2 + travel * progress, 0),
      width: innerSize.width * 0.2,
      height: innerSize.height * 2.2,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.45),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EmblemSheenPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.tier != tier;
}

class _RankEmblemPainter extends CustomPainter {
  _RankEmblemPainter({
    required this.tier,
    required this.active,
    required this.hasGlyph,
    required this.division,
  });

  final RankTier tier;
  final bool active;
  final bool hasGlyph;
  final int division;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final pad = s * 0.055;
    final innerSize = Size(size.width - pad * 2, size.height - pad * 2);
    final shape = rankShapeFor(tier);
    final center = innerSize.center(Offset.zero);
    // Tělo se zmenšuje, aby křídlům zůstal prostor po stranách.
    // Divize I drží plný čistý tvar, II je mezi, III nechává nejvíc místa křídlům.
    final baseScale = _bodyScaleFor(tier);
    final bodyScale = division <= 1
        ? 1.0
        : division == 2
            ? (1 + baseScale) / 2
            : baseScale;
    final body = bodyScale >= 1
        ? rankShapePath(shape, innerSize)
        : rankShapePath(shape, innerSize).transform(
            (Matrix4.identity()
                  ..translateByDouble(center.dx, center.dy, 0, 1)
                  ..scaleByDouble(bodyScale, bodyScale, 1, 1)
                  ..translateByDouble(-center.dx, -center.dy, 0, 1))
                .storage,
          );
    final rect = Offset.zero & innerSize;
    final color = tier.color;
    final accent = tier.accent;

    // Jemná záře pod emblémem – s divizí sílí.
    canvas.drawPath(
      body.shift(Offset(pad, pad)),
      Paint()
        ..color = accent.withValues(
          alpha: active ? 0.42 : 0.16 + division * 0.03,
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.14),
    );

    canvas.save();
    canvas.translate(pad, pad);

    // Aura kolem nejvyššího ranku.
    if (tier == RankTier.alpha) {
      canvas.drawCircle(
        innerSize.center(Offset.zero),
        innerSize.shortestSide * 0.46,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.012
          ..color = accent.withValues(alpha: 0.4)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
      );
    }

    // Křídla a ozdoby za tělem – podle tieru a divize.
    _paintWings(canvas, innerSize, color, accent);

    // Tmavý stín pod tělem pro hloubku.
    canvas.drawPath(
      body.shift(Offset(0, s * 0.014)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.022),
    );

    // Kovové tělo.
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, Colors.white, 0.18)!,
            color,
            Color.lerp(color, AppTheme.bg, 0.5)!,
          ],
          stops: const [0.0, 0.46, 1.0],
        ).createShader(rect),
    );

    // Fasetové linky u klenotu.
    if (shape == RankShape.gem) {
      _paintFacets(canvas, innerSize, s);
    }

    // Odlesk na horní hraně + stín u spodní hrany.
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.45),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.48],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.transparent,
            Colors.black.withValues(alpha: 0.38),
          ],
          stops: const [0.0, 0.58, 1.0],
        ).createShader(rect),
    );
    canvas.restore();

    // Tmavý obrys pro hloubku + světlá hrana.
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.05
        ..color = Colors.black.withValues(alpha: 0.35),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.026
        ..color = Color.lerp(accent, Colors.white, 0.2)!,
    );

    // Vnitřní bevel.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(0.87);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014
        ..color = Colors.white.withValues(alpha: active ? 0.4 : 0.26),
    );
    canvas.restore();

    // Znak vyplňuje celý emblém – žádný prázdný tmavý medailon.
    final glyphBox = Rect.fromCenter(
      center: center,
      width: s * 0.46,
      height: s * 0.46,
    );

    // Jemná energie pod znakem u vyšších tierů.
    if (tier.index >= RankTier.platinum.index) {
      canvas.drawCircle(
        center,
        s * 0.24,
        Paint()
          ..color = accent.withValues(alpha: tier == RankTier.alpha ? 0.3 : 0.18)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.1),
      );
    }

    final glyphColor = switch (tier) {
      RankTier.iron || RankTier.bronze => Colors.white.withValues(alpha: 0.92),
      RankTier.silver ||
      RankTier.gold ||
      RankTier.platinum ||
      RankTier.diamond =>
        Color.lerp(color, Colors.black, 0.62)!,
      RankTier.master => Color.lerp(accent, Colors.white, 0.45)!,
      RankTier.grandmaster => accent,
      RankTier.alpha => Colors.white,
    };

    // Vyrytý stín + samotný znak.
    _paintGlyph(
      canvas,
      glyphBox.shift(Offset(s * 0.006, s * 0.012)),
      Colors.black.withValues(alpha: 0.38),
    );
    _paintGlyph(canvas, glyphBox, glyphColor);

    // Koruna na vrcholu u nejsilnějších ranků.
    if (tier == RankTier.grandmaster) {
      _paintCrown(canvas, innerSize, color, accent, floating: false);
    } else if (tier == RankTier.alpha) {
      _paintCrown(canvas, innerSize, color, accent, floating: true);
      _paintSparkles(canvas, innerSize, accent);
    }

    canvas.restore();
  }

  void _paintCrown(
    Canvas canvas,
    Size size,
    Color color,
    Color accent, {
    required bool floating,
  }) {
    final s = size.shortestSide;
    final cx = size.width / 2;
    final width = size.width * (floating ? 0.36 : 0.3);
    final height = s * (floating ? 0.19 : 0.17);
    final top = size.height * (floating ? 0.0 : 0.025);
    Offset p(double x, double y) => Offset(
          cx + (x - 0.5) * width,
          top + y * height,
        );

    final crown = Path()
      ..addPolygon([
        p(0.0, 0.74),
        p(0.1, 0.2),
        p(0.3, 0.54),
        p(0.5, 0.02),
        p(0.7, 0.54),
        p(0.9, 0.2),
        p(1.0, 0.74),
        p(0.84, 0.94),
        p(0.16, 0.94),
      ], true);

    final rect = Offset.zero & size;
    if (floating) {
      canvas.drawPath(
        crown,
        Paint()
          ..color = accent.withValues(alpha: 0.55)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.045),
      );
    }

    canvas.drawPath(
      crown,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            accent,
            Color.lerp(color, AppTheme.bg, 0.25)!,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(rect),
    );
    canvas.drawPath(
      crown,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014
        ..color = Colors.black.withValues(alpha: 0.45),
    );
    canvas.drawPath(
      crown,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.007
        ..color = Colors.white.withValues(alpha: 0.7),
    );

    // Perly na hrotech.
    final jewel = Paint()..color = Colors.white;
    for (final tip in [p(0.1, 0.2), p(0.5, 0.02), p(0.9, 0.2)]) {
      canvas.drawCircle(tip, s * 0.014, jewel);
    }
  }

  void _paintSparkles(Canvas canvas, Size size, Color accent) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.006);
    const spots = [
      Offset(0.12, 0.24),
      Offset(0.88, 0.18),
      Offset(0.2, 0.74),
      Offset(0.84, 0.8),
    ];
    for (final spot in spots) {
      final c = Offset(spot.dx * size.width, spot.dy * size.height);
      final r = s * 0.028;
      final path = Path()
        ..addPolygon([
          Offset(c.dx, c.dy - r),
          Offset(c.dx + r * 0.24, c.dy - r * 0.24),
          Offset(c.dx + r, c.dy),
          Offset(c.dx + r * 0.24, c.dy + r * 0.24),
          Offset(c.dx, c.dy + r),
          Offset(c.dx - r * 0.24, c.dy + r * 0.24),
          Offset(c.dx - r, c.dy),
          Offset(c.dx - r * 0.24, c.dy - r * 0.24),
        ], true);
      canvas.drawPath(path, paint);
    }
  }

  void _paintWings(Canvas canvas, Size size, Color color, Color accent) {
    final wings = rankWingsFor(tier);
    if (wings == RankWings.none) return;

    // Divize I drží čistý základ, II přidá křídla, III plná vrstvená křídla.
    if (division <= 1) return;

    final shape = _wingShape(wings);
    if (shape.isEmpty) return;

    final s = size.shortestSide;
    final rect = Offset.zero & size;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.013
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.black.withValues(alpha: 0.5);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.008
      ..strokeJoin = StrokeJoin.round
      ..color = accent.withValues(alpha: 0.6);
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.007
      ..strokeCap = StrokeCap.round
      ..color = Colors.black.withValues(alpha: 0.28);
    final shine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.01
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.45);

    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(accent, Colors.white, 0.35)!,
          accent,
          color,
          Color.lerp(color, AppTheme.bg, 0.5)!,
        ],
        stops: const [0.0, 0.24, 0.6, 1.0],
      ).createShader(rect);
    final backFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(color, AppTheme.bg, 0.25)!,
          Color.lerp(color, AppTheme.bg, 0.8)!,
        ],
      ).createShader(rect);

    Offset sp(Offset point, double scale) => Offset(
          (0.5 + (point.dx - 0.5) * scale) * size.width,
          (0.5 + (point.dy - 0.5) * scale) * size.height,
        );

    void drawWing(double scale, Paint paint, {required bool detail}) {
      final points = [for (final point in shape) sp(point, scale)];
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, paint);
      canvas.drawPath(path, outline);

      if (detail) {
        // Paprsky peří.
        canvas.save();
        canvas.clipPath(path);
        final root = sp(const Offset(0.6, 0.48), scale);
        for (final y in const [0.18, 0.34, 0.5, 0.66]) {
          final end = sp(Offset(1.06, y), scale);
          final ctrl = sp(Offset(0.84, 0.5 + (y - 0.5) * 0.55), scale);
          canvas.drawPath(
            Path()
              ..moveTo(root.dx, root.dy)
              ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy),
            groove,
          );
        }
        canvas.restore();

        // Světlo na horní hraně křídla.
        canvas.drawPath(
          Path()
            ..moveTo(points.first.dx, points.first.dy)
            ..lineTo(points[2].dx, points[2].dy),
          shine,
        );
        canvas.drawPath(path, rim);
      }
    }

    void drawBoth(double scale, Paint paint, {required bool detail}) {
      drawWing(scale, paint, detail: detail);
      canvas.save();
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
      drawWing(scale, paint, detail: detail);
      canvas.restore();
    }

    // Vrstvení: zadní tmavá křídla + přední jasnější přes ně.
    if (division >= 3) {
      drawBoth(1.0, backFill, detail: false);
      drawBoth(0.8, fill, detail: true);
    } else {
      drawBoth(0.68, fill, detail: true);
    }
  }

  /// Jak moc zmenšit tělo, aby se křídla vešla po stranách.
  double _bodyScaleFor(RankTier tier) => switch (tier) {
        RankTier.iron => 0.86,
        RankTier.bronze => 0.84,
        RankTier.silver => 0.82,
        RankTier.gold => 0.8,
        RankTier.platinum => 0.77,
        RankTier.diamond => 0.75,
        RankTier.master => 0.72,
        RankTier.grandmaster => 0.69,
        RankTier.alpha => 0.67,
      };

  /// Silueta křídla pro pravou stranu; levá se zrcadlí.
  List<Offset> _wingShape(RankWings wings) => switch (wings) {
        RankWings.none => const [],
        // Iron – krátké ploutve.
        RankWings.fins => const [
            Offset(0.62, 0.42),
            Offset(0.78, 0.3),
            Offset(0.9, 0.24),
            Offset(0.84, 0.38),
            Offset(0.98, 0.46),
            Offset(0.84, 0.52),
            Offset(0.88, 0.66),
            Offset(0.74, 0.58),
            Offset(0.64, 0.5),
          ],
        // Bronze – hranaté čepele.
        RankWings.edges => const [
            Offset(0.6, 0.4),
            Offset(0.76, 0.24),
            Offset(0.9, 0.08),
            Offset(0.9, 0.26),
            Offset(1.02, 0.3),
            Offset(0.9, 0.42),
            Offset(1.0, 0.54),
            Offset(0.86, 0.56),
            Offset(0.9, 0.74),
            Offset(0.76, 0.62),
            Offset(0.62, 0.5),
          ],
        // Silver a Gold – klasická křídla s peřím.
        RankWings.feather => const [
            Offset(0.58, 0.4),
            Offset(0.74, 0.22),
            Offset(0.88, 0.08),
            Offset(1.02, 0.04),
            Offset(0.94, 0.22),
            Offset(1.06, 0.24),
            Offset(0.94, 0.38),
            Offset(1.04, 0.42),
            Offset(0.9, 0.52),
            Offset(0.96, 0.66),
            Offset(0.84, 0.6),
            Offset(0.76, 0.76),
            Offset(0.62, 0.62),
          ],
        // Platinum – ostré čepele.
        RankWings.blades => const [
            Offset(0.6, 0.36),
            Offset(0.78, 0.2),
            Offset(0.98, 0.06),
            Offset(0.96, 0.24),
            Offset(1.06, 0.32),
            Offset(0.92, 0.4),
            Offset(1.04, 0.5),
            Offset(0.9, 0.54),
            Offset(0.94, 0.7),
            Offset(0.8, 0.6),
            Offset(0.64, 0.48),
          ],
        // Diamond – krystalické střepy.
        RankWings.ice => const [
            Offset(0.62, 0.4),
            Offset(0.76, 0.3),
            Offset(0.82, 0.02),
            Offset(0.9, 0.26),
            Offset(1.04, 0.16),
            Offset(0.94, 0.34),
            Offset(1.06, 0.44),
            Offset(0.9, 0.46),
            Offset(0.94, 0.66),
            Offset(0.8, 0.56),
            Offset(0.64, 0.5),
          ],
        // Master – dračí křídla s membránou.
        RankWings.dragon => const [
            Offset(0.56, 0.36),
            Offset(0.72, 0.22),
            Offset(0.9, 0.0),
            Offset(0.88, 0.22),
            Offset(1.02, 0.14),
            Offset(0.94, 0.32),
            Offset(1.08, 0.4),
            Offset(0.92, 0.44),
            Offset(0.96, 0.64),
            Offset(0.82, 0.56),
            Offset(0.82, 0.76),
            Offset(0.7, 0.6),
            Offset(0.58, 0.48),
          ],
        // Grandmaster – plamenná křídla.
        RankWings.phoenix => const [
            Offset(0.56, 0.34),
            Offset(0.7, 0.14),
            Offset(0.82, -0.02),
            Offset(0.84, 0.16),
            Offset(0.94, 0.02),
            Offset(0.92, 0.22),
            Offset(1.06, 0.26),
            Offset(0.94, 0.34),
            Offset(1.06, 0.48),
            Offset(0.9, 0.46),
            Offset(0.94, 0.64),
            Offset(0.8, 0.56),
            Offset(0.84, 0.76),
            Offset(0.7, 0.62),
            Offset(0.58, 0.5),
          ],
        // Alpha – andělská vrstvená křídla.
        RankWings.angelic => const [
            Offset(0.56, 0.32),
            Offset(0.68, 0.12),
            Offset(0.8, -0.04),
            Offset(0.82, 0.12),
            Offset(0.9, 0.0),
            Offset(0.9, 0.18),
            Offset(1.06, 0.2),
            Offset(0.94, 0.3),
            Offset(1.08, 0.42),
            Offset(0.9, 0.42),
            Offset(1.02, 0.58),
            Offset(0.86, 0.52),
            Offset(0.92, 0.72),
            Offset(0.78, 0.6),
            Offset(0.76, 0.8),
            Offset(0.62, 0.62),
          ],
      };

  void _paintGlyph(Canvas canvas, Rect box, Color color) {
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = color;
    Offset p(double x, double y) =>
        Offset(box.left + x * box.width, box.top + y * box.height);

    switch (rankGlyphFor(tier)) {
      case RankGlyph.chevron1:
        _paintChevrons(canvas, box, color, 1);
      case RankGlyph.chevron2:
        _paintChevrons(canvas, box, color, 2);
      case RankGlyph.chevron3:
        _paintChevrons(canvas, box, color, 3);
      case RankGlyph.crown:
        final crown = Path()
          ..addPolygon([
            p(0.08, 0.38),
            p(0.28, 0.56),
            p(0.5, 0.22),
            p(0.72, 0.56),
            p(0.92, 0.38),
            p(0.86, 0.82),
            p(0.14, 0.82),
          ], true);
        canvas.drawPath(crown, fill);
        for (final tip in [p(0.08, 0.3), p(0.5, 0.14), p(0.92, 0.3)]) {
          canvas.drawCircle(tip, box.width * 0.05, fill);
        }
      case RankGlyph.gem:
        final gem = Path()
          ..addPolygon([
            p(0.22, 0.28),
            p(0.78, 0.28),
            p(0.96, 0.46),
            p(0.5, 0.94),
            p(0.04, 0.46),
          ], true);
        canvas.drawPath(gem, fill);
        final facet = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = box.width * 0.045
          ..color = AppTheme.bg.withValues(alpha: 0.55);
        canvas.drawLine(p(0.22, 0.28), p(0.5, 0.52), facet);
        canvas.drawLine(p(0.78, 0.28), p(0.5, 0.52), facet);
        canvas.drawLine(p(0.04, 0.46), p(0.5, 0.52), facet);
        canvas.drawLine(p(0.96, 0.46), p(0.5, 0.52), facet);
        canvas.drawLine(p(0.5, 0.52), p(0.5, 0.94), facet);
      case RankGlyph.spark:
        final spark = Path()
          ..addPolygon([
            p(0.5, 0.05),
            p(0.6, 0.4),
            p(0.95, 0.5),
            p(0.6, 0.6),
            p(0.5, 0.95),
            p(0.4, 0.6),
            p(0.05, 0.5),
            p(0.4, 0.4),
          ], true);
        canvas.drawPath(spark, fill);
      case RankGlyph.star:
        canvas.drawPath(_glyphStar(box, 5, 0.46), fill);
      case RankGlyph.starBurst:
        canvas.drawPath(_glyphStar(box, 8, 0.56), fill);
      case RankGlyph.bolt:
        final bolt = Path()
          ..addPolygon([
            p(0.58, 0.04),
            p(0.22, 0.55),
            p(0.46, 0.55),
            p(0.38, 0.96),
            p(0.8, 0.42),
            p(0.54, 0.42),
          ], true);
        canvas.drawPath(bolt, fill);
    }
  }

  void _paintChevrons(Canvas canvas, Rect box, Color color, int count) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = box.width * 0.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    const depth = 0.2;
    const step = 0.28;
    final total = depth + step * (count - 1);
    final start = 0.5 - total / 2;

    for (var i = 0; i < count; i++) {
      final y = start + i * step;
      final path = Path()
        ..moveTo(
          box.left + box.width * 0.16,
          box.top + box.height * y,
        )
        ..lineTo(
          box.left + box.width * 0.5,
          box.top + box.height * (y + depth),
        )
        ..lineTo(
          box.left + box.width * 0.84,
          box.top + box.height * y,
        );
      canvas.drawPath(path, paint);
    }
  }

  Path _glyphStar(Rect box, int points, double innerRatio) {
    final center = box.center;
    final outer = box.shortestSide / 2 * 0.96;
    final inner = outer * innerRatio;
    final pts = <Offset>[];

    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / points;
      pts.add(
        Offset(
          center.dx + math.cos(angle) * radius,
          center.dy + math.sin(angle) * radius,
        ),
      );
    }

    return Path()..addPolygon(pts, true);
  }

  void _paintFacets(Canvas canvas, Size size, double s) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.012
      ..color = Colors.white.withValues(alpha: 0.24);
    Offset p(double x, double y) =>
        Offset(x * size.width, y * size.height);

    canvas.drawLine(p(0.24, 0.08), p(0.5, 0.5), paint);
    canvas.drawLine(p(0.76, 0.08), p(0.5, 0.5), paint);
    canvas.drawLine(p(0.0, 0.34), p(0.5, 0.5), paint);
    canvas.drawLine(p(1.0, 0.34), p(0.5, 0.5), paint);
    canvas.drawLine(p(0.5, 0.5), p(0.5, 1.0), paint);
  }

  @override
  bool shouldRepaint(_RankEmblemPainter oldDelegate) =>
      oldDelegate.tier != tier ||
      oldDelegate.active != active ||
      oldDelegate.hasGlyph != hasGlyph ||
      oldDelegate.division != division;
}

/// Velký kruhový odznak s ikonou ranku a římskou divizí.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, this.size = 64});

  final RankValue? rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = rank;
    final division = value?.division;
    final glyph = value == null
        ? null
        : division == null
            ? 'α'
            : const ['I', 'II', 'III'][division - 1];

    return RankEmblem(
      tier: value?.tier,
      size: size,
      glyph: glyph,
      division: value == null ? 1 : (division ?? 3),
      active: value != null,
    );
  }
}

/// Samostatný emblém tieru bez divize – pro přehled ranků a vysvětlivky.
class RankTierMark extends StatelessWidget {
  const RankTierMark({
    super.key,
    required this.tier,
    this.size = 44,
    this.division = 3,
    this.active = false,
  });

  final RankTier tier;
  final double size;
  final int division;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return RankEmblem(
      tier: tier,
      size: size,
      division: division,
      active: active,
    );
  }
}

/// Malý štítek s celým názvem ranku.
class RankPill extends StatelessWidget {
  const RankPill({super.key, required this.rank, this.dense = false});

  final RankValue? rank;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final value = rank;
    final color = value?.tier.color ?? AppTheme.textMuted;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: value == null ? 0.06 : 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) ...[
            Icon(
              value.tier.icon,
              size: dense ? 11 : 13,
              color: color,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            value?.label ?? '—',
            style: TextStyle(
              fontSize: dense ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tenká lišta postupu k dalšímu ranku.
class RankProgressBar extends StatelessWidget {
  const RankProgressBar({
    super.key,
    required this.rank,
    this.showLabel = true,
  });

  final RankValue rank;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final next = rank.nextLabel;
    final percent = (rank.progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  next == null ? 'Max rank reached' : 'Next: $next',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                next == null ? '100 %' : '$percent %',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: rank.tier.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: rank.progress,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            color: rank.tier.color,
          ),
        ),
      ],
    );
  }
}

/// Ikona skupiny – drží se stejného vizuálního jazyka jako zbytek appky.
IconData rankGroupIcon(String group) => switch (group) {
      'Arms' => Icons.fitness_center_rounded,
      'Legs' => Icons.directions_run_rounded,
      'Back' => Icons.airline_seat_recline_normal_rounded,
      'Chest' => Icons.favorite_rounded,
      'Shoulders' => Icons.accessibility_new_rounded,
      'Abs' => Icons.self_improvement_rounded,
      _ => Icons.circle_outlined,
    };

String formatRankKg(double kg) {
  if ((kg - kg.roundToDouble()).abs() < 0.05) return kg.round().toString();
  return kg.toStringAsFixed(1);
}

/// Výběr tabulky standardů – muži, nebo ženy.
///
/// Strength Level publikuje pro každý cvik obě tabulky; tenhle přepínač
/// rozhoduje, která se použije.
class RankSexSelector extends StatelessWidget {
  const RankSexSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final RankSex? value;
  final ValueChanged<RankSex> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _choice(
            RankSex.male,
            'Men',
            Icons.male_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _choice(
            RankSex.female,
            'Women',
            Icons.female_rounded,
          ),
        ),
      ],
    );
  }

  Widget _choice(RankSex sex, String label, IconData icon) {
    final selected = value == sex;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onChanged(sex),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.accent.withValues(alpha: 0.16)
                : AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppTheme.accent
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppTheme.accentBright : AppTheme.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
