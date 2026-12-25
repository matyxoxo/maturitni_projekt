import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/exercise_thumbnail.dart';
import 'rank_model.dart';
import 'rank_promotion.dart';
import 'rank_widgets.dart';

/// Celoobrazovková oslava povýšení, ve stylu "stories".
///
/// Jedno povýšení = jedna stránka. Klepnutí nebo tlačítko Next přejde
/// na další, poslední stránka má tlačítko Continue, které okno zavře.
class RankPromotionScreen extends StatefulWidget {
  const RankPromotionScreen({
    super.key,
    required this.promotions,
    this.exerciseImages = const {},
  }) : assert(promotions.length > 0, 'potrebuje aspon jedno povyseni');

  final List<RankPromotion> promotions;

  /// Název cviku → adresa obrázku (cviky bez obrázku mají zástupnou ikonu).
  final Map<String, String?> exerciseImages;

  @override
  State<RankPromotionScreen> createState() => _RankPromotionScreenState();
}

class _RankPromotionScreenState extends State<RankPromotionScreen> {
  int _index = 0;

  bool get _isLast => _index == widget.promotions.length - 1;

  void _next() {
    if (_isLast) {
      Navigator.of(context).pop();
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final promotion = widget.promotions[_index];
    final color = promotion.after.tier.color;

    return PopScope(
      // Zpět tlačítkem se okno zavře stejně jako přes Continue.
      canPop: true,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _next,
          child: Stack(
            children: [
              // Pozadí se jemně přebarvuje do barvy nového stupně.
              Positioned.fill(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.2),
                      radius: 1.1,
                      colors: [color.withValues(alpha: 0.28), Colors.black],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _PromotionPage(
                    key: ValueKey(_index),
                    promotion: promotion,
                    imageUrl: widget.exerciseImages[promotion.name],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _StoryBars(
                    count: widget.promotions.length,
                    current: _index,
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(_isLast ? 'Continue' : 'Next'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Proužky nahoře: hotové a aktuální stránky jsou vyplněné.
class _StoryBars extends StatelessWidget {
  const _StoryBars({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Container(
              height: 3,
              margin: EdgeInsets.only(right: i == count - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: i <= current ? Colors.white : Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

/// Jedna stránka: cvik, emblém, nový rank a efekty.
///
/// Scénář (t = 0–1 přes celou animaci):
///  0.00–0.12  cvik a starý emblém se objeví
///  0.12–0.40  nabíjení: emblém se třese, záře roste, do středu se stahují jiskry
///  0.40–0.46  výbuch: záblesk, rázové vlny, otřes, vibrace, přepnutí emblému
///  0.46–0.85  nový emblém "vyskočí", paprsky, konfety, texty po jednom
///  potom      emblém se vznáší, paprsky se točí, nahoru stoupají jiskry
class _PromotionPage extends StatefulWidget {
  const _PromotionPage({super.key, required this.promotion, this.imageUrl});

  final RankPromotion promotion;
  final String? imageUrl;

  @override
  State<_PromotionPage> createState() => _PromotionPageState();
}

class _PromotionPageState extends State<_PromotionPage>
    with TickerProviderStateMixin {
  late final AnimationController _master;
  late final AnimationController _idle;
  late final _Fx _fx;
  bool _hapticDone = false;

  RankPromotion get _p => widget.promotion;

  /// Síla efektů podle důležitosti povýšení.
  double get _strength => _p.isEpic
      ? 1.0
      : _p.isSubtle
      ? 0.45
      : 0.75;

  Duration get _duration => Duration(
    milliseconds: _p.isEpic
        ? 4800
        : _p.isSubtle
        ? 3000
        : 3800,
  );

  @override
  void initState() {
    super.initState();
    _master = AnimationController(vsync: this, duration: _duration);
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _fx = _Fx.generate(
      math.Random(_p.name.hashCode ^ _p.after.points.floor()),
      tier: _p.after.tier,
      strength: _strength,
      durationSeconds: _duration.inMilliseconds / 1000,
    );
    _master.addListener(_maybeHaptic);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_master.isAnimating || _master.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduce motion: rovnou výsledek, bez efektů.
      _master.value = 1;
      return;
    }
    _master.forward();
    _idle.repeat();
  }

  /// Vibrace v momentě výbuchu, jemná při nabíjení.
  void _maybeHaptic() {
    if (_hapticDone || _master.value < _kBurst) return;
    _hapticDone = true;
    if (_p.isEpic || _p.level == RankPromotionLevel.tier) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _master.dispose();
    _idle.dispose();
    super.dispose();
  }

  String get _caption => switch (_p.kind) {
    RankPromotionKind.global => 'OVERALL RANK UNLOCKED',
    RankPromotionKind.exercise =>
      _p.level == RankPromotionLevel.firstRank ? 'FIRST RANK' : 'RANK UP',
  };

  @override
  Widget build(BuildContext context) {
    final tier = _p.after.tier;
    final animated = !MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: Listenable.merge([_master, _idle]),
      builder: (context, _) {
        final t = _master.value;
        final idle = _idle.value;

        final intro = Curves.easeOut.transform(_curve(t, 0, 0.12));
        final charge = Curves.easeIn.transform(_curve(t, 0.12, _kBurst));
        final popRaw = _curve(t, _kBurst, 0.8);
        final pop = Curves.elasticOut.transform(popRaw);
        final afterBurst = t >= _kBurst;

        // Záblesk s rychlým náběhem a pomalým doznívaním.
        final flash = _curve(t, 0.37, _kBurst) * (1 - _curve(t, _kBurst, 0.58));

        // Otřes celé scény při výbuchu, třes emblému při nabíjení.
        final quake = _curve(t, _kBurst, 0.56);
        final shakeScene = animated
            ? Offset(
                math.sin(t * 190) *
                    7 *
                    _strength *
                    (1 - quake) *
                    (quake > 0 ? 1 : 0),
                math.cos(t * 170) *
                    7 *
                    _strength *
                    (1 - quake) *
                    (quake > 0 ? 1 : 0),
              )
            : Offset.zero;
        final shakeEmblem = animated && !afterBurst
            ? Offset(
                math.sin(t * 260) * 4.5 * charge,
                math.cos(t * 230) * 3.0 * charge,
              )
            : Offset.zero;
        final bob = afterBurst && animated
            ? math.sin(idle * math.pi * 2 * 2) * 5 * _curve(t, 0.7, 0.9)
            : 0.0;

        // Záře: roste při nabíjení, po výbuchu plná a pulzuje.
        final glow = afterBurst
            ? (0.8 + 0.2 * math.sin(idle * math.pi * 2 * 3)) * _strength
            : charge * 0.55 * _strength;

        final caption = Curves.easeOut.transform(_curve(t, 0.5, 0.62));
        final label = Curves.easeOutBack.transform(_curve(t, 0.52, 0.74));
        final transition = Curves.easeOut.transform(_curve(t, 0.68, 0.84));

        // První rank: před výbuchem jen tmavá silueta budoucího emblému.
        final firstRank = _p.before == null;

        return Transform.translate(
          offset: shakeScene,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 90),
                  // Na malých displejích se obsah jen zmenší, aby se vešel.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Opacity(
                          opacity: caption,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - caption)),
                            child: Text(
                              _caption,
                              style: TextStyle(
                                color: tier.accent,
                                letterSpacing: 3,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_p.kind == RankPromotionKind.exercise)
                          Opacity(
                            opacity: intro,
                            child: Transform.scale(
                              scale: 0.85 + 0.15 * intro,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: tier.color.withValues(
                                      alpha: 0.35 + 0.45 * glow.clamp(0, 1),
                                    ),
                                    width: 2,
                                  ),
                                ),
                                child: ExerciseThumbnail(
                                  gifUrl: widget.imageUrl,
                                  size: 96,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 14),
                        Opacity(
                          opacity: intro,
                          child: Text(
                            _p.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: 260,
                          height: 260,
                          child: Stack(
                            alignment: Alignment.center,
                            // Efekty mají přesahovat přes celou obrazovku.
                            clipBehavior: Clip.none,
                            children: [
                              if (animated)
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _FxPainter(
                                      fx: _fx,
                                      t: t,
                                      idle: idle,
                                      strength: _strength,
                                    ),
                                  ),
                                ),
                              // Záře za emblémem.
                              if (glow > 0)
                                Container(
                                  width: 150,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: tier.color.withValues(
                                          alpha: (0.75 * glow).clamp(0, 1),
                                        ),
                                        blurRadius: 90 * glow,
                                        spreadRadius: 30 * glow,
                                      ),
                                    ],
                                  ),
                                ),
                              // Před výbuchem: starý emblém (nebo silueta).
                              if (!afterBurst)
                                Opacity(
                                  opacity: intro,
                                  child: Transform.translate(
                                    offset: shakeEmblem,
                                    child: Transform.scale(
                                      scale: (0.9 + 0.1 * intro) + 0.1 * charge,
                                      child: firstRank
                                          ? ColorFiltered(
                                              colorFilter: ColorFilter.mode(
                                                Color.lerp(
                                                  Colors.black,
                                                  tier.color,
                                                  charge * 0.35,
                                                )!,
                                                BlendMode.srcATop,
                                              ),
                                              child: RankEmblem(
                                                tier: tier,
                                                division:
                                                    _p.after.division ?? 3,
                                                size: 240,
                                              ),
                                            )
                                          : RankEmblem(
                                              tier: _p.before!.tier,
                                              division:
                                                  _p.before!.division ?? 3,
                                              size: 240,
                                            ),
                                    ),
                                  ),
                                ),
                              // Po výbuchu: nový emblém vyskočí a vznáší se.
                              if (afterBurst)
                                Transform.translate(
                                  offset: Offset(0, bob),
                                  child: Transform.scale(
                                    scale: (0.35 + 0.65 * pop).clamp(0.0, 1.5),
                                    child: RankEmblem(
                                      tier: tier,
                                      division: _p.after.division ?? 3,
                                      size: 240,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Opacity(
                          opacity: label.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: 0.6 + 0.4 * label,
                            child: Text(
                              _p.after.label,
                              style: TextStyle(
                                color: tier.color,
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                shadows: [
                                  Shadow(
                                    color: tier.color.withValues(alpha: 0.6),
                                    blurRadius: 18 * _strength,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Opacity(
                          opacity: transition,
                          child: Transform.translate(
                            offset: Offset(0, 12 * (1 - transition)),
                            child: Text(
                              _p.transitionLabel,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bílý záblesk přes celou obrazovku.
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.white.withValues(
                      alpha: (flash * 0.7 * _strength).clamp(0, 1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Okamžik výbuchu (podíl celé animace).
const double _kBurst = 0.42;

/// Část animace [t] mezi [from] a [to], oříznutá na 0–1.
double _curve(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

// ============================================================
//  Efekty (bez balíčku)
// ============================================================

class _Confetto {
  const _Confetto({
    required this.angle,
    required this.speed,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.flip,
    required this.color,
    required this.round,
  });

  final double angle;
  final double speed;
  final double size;
  final double rotation;
  final double spin;
  final double flip;
  final Color color;
  final bool round;
}

class _Spark {
  const _Spark({
    required this.angle,
    required this.distance,
    required this.phase,
    required this.size,
  });

  final double angle;
  final double distance;
  final double phase;
  final double size;
}

/// Všechny náhodné hodnoty efektů – počítají se jednou, aby animace
/// byla při překreslení stejná (a šla otestovat).
class _Fx {
  const _Fx({
    required this.confetti,
    required this.converging,
    required this.ambient,
    required this.tier,
    required this.durationSeconds,
  });

  factory _Fx.generate(
    math.Random random, {
    required RankTier tier,
    required double strength,
    required double durationSeconds,
  }) {
    final colors = [tier.color, tier.accent, Colors.white];
    final confettiCount = (110 * strength).round();
    final sparkCount = (28 * strength).round().clamp(10, 28);
    return _Fx(
      tier: tier,
      durationSeconds: durationSeconds,
      confetti: List.generate(confettiCount, (_) {
        // Většina letí nahoru a do stran, pak padá dolů.
        final angle =
            -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.3;
        return _Confetto(
          angle: angle,
          speed: 260 + random.nextDouble() * 520,
          size: 6 + random.nextDouble() * 7,
          rotation: random.nextDouble() * math.pi * 2,
          spin: (random.nextDouble() - 0.5) * 14,
          flip: 3 + random.nextDouble() * 6,
          color: colors[random.nextInt(colors.length)],
          round: random.nextInt(4) == 0,
        );
      }),
      converging: List.generate(
        sparkCount,
        (_) => _Spark(
          angle: random.nextDouble() * math.pi * 2,
          distance: 150 + random.nextDouble() * 160,
          phase: random.nextDouble() * 0.5,
          size: 2 + random.nextDouble() * 3,
        ),
      ),
      ambient: List.generate(
        16,
        (_) => _Spark(
          angle: (random.nextDouble() - 0.5) * 2, // vodorovná poloha -1..1
          distance: 0.6 + random.nextDouble() * 0.8, // rychlost
          phase: random.nextDouble(),
          size: 2 + random.nextDouble() * 3,
        ),
      ),
    );
  }

  final List<_Confetto> confetti;
  final List<_Spark> converging;
  final List<_Spark> ambient;
  final RankTier tier;
  final double durationSeconds;
}

class _FxPainter extends CustomPainter {
  const _FxPainter({
    required this.fx,
    required this.t,
    required this.idle,
    required this.strength,
  });

  final _Fx fx;
  final double t;
  final double idle;
  final double strength;

  static const double _gravity = 700;
  static const double _drag = 1.7;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    _paintRays(canvas, center);
    _paintConverging(canvas, center);
    _paintShockwaves(canvas, center);
    _paintConfetti(canvas, center);
    _paintAmbient(canvas, center);
  }

  /// Paprsky světla za emblémem, které se pomalu točí.
  void _paintRays(Canvas canvas, Offset center) {
    final appear = Curves.easeOut.transform(_curve(t, _kBurst, 0.65));
    if (appear <= 0) return;
    const radius = 420.0;
    const rays = 12;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          fx.tier.accent.withValues(alpha: 0.42 * appear * strength),
          fx.tier.accent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    final spin = idle * math.pi * 2 * 0.5;
    for (var i = 0; i < rays; i++) {
      final a = spin + i * (math.pi * 2 / rays);
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(a - 0.09) * radius,
          center.dy + math.sin(a - 0.09) * radius,
        )
        ..lineTo(
          center.dx + math.cos(a + 0.09) * radius,
          center.dy + math.sin(a + 0.09) * radius,
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  /// Jiskry, které se při nabíjení stahují k emblému.
  void _paintConverging(Canvas canvas, Offset center) {
    final c = _curve(t, 0.12, _kBurst);
    if (c <= 0 || t >= _kBurst) return;
    for (final spark in fx.converging) {
      final local = ((c - spark.phase * 0.6) / (1 - spark.phase * 0.6)).clamp(
        0.0,
        1.0,
      );
      if (local <= 0) continue;
      final eased = Curves.easeIn.transform(local);
      final radius = spark.distance * (1 - eased) + 20;
      final angle = spark.angle + eased * 2.2;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final alpha = math.sin(local * math.pi).clamp(0.0, 1.0);
      canvas.drawCircle(
        pos,
        spark.size,
        Paint()
          ..color = fx.tier.accent.withValues(alpha: alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  /// Rázové vlny rozbíhající se od emblému při výbuchu.
  void _paintShockwaves(Canvas canvas, Offset center) {
    final waves = strength > 0.9 ? 3 : 2;
    for (var i = 0; i < waves; i++) {
      final q = _curve(t, _kBurst + i * 0.04, _kBurst + 0.2 + i * 0.04);
      if (q <= 0 || q >= 1) continue;
      final eased = Curves.easeOut.transform(q);
      canvas.drawCircle(
        center,
        50 + 340 * eased,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (10 * (1 - q)).clamp(0.5, 10)
          ..color = (i.isEven ? fx.tier.accent : fx.tier.color).withValues(
            alpha: (1 - q) * 0.9,
          ),
      );
    }
  }

  /// Konfety: vystřelí od emblému, zpomalují odporem vzduchu, padají
  /// a při pádu se překlápí (zúžení šířky podle cos).
  void _paintConfetti(Canvas canvas, Offset center) {
    final seconds = (t - _kBurst) * fx.durationSeconds;
    if (seconds <= 0) return;
    const lifetime = 3.2;
    if (seconds > lifetime) return;
    final fade = (1 - ((seconds - 2.2) / 1.0)).clamp(0.0, 1.0);
    final dragFactor = (1 - math.exp(-_drag * seconds)) / _drag;

    for (final p in fx.confetti) {
      final x = center.dx + math.cos(p.angle) * p.speed * dragFactor;
      final y =
          center.dy +
          math.sin(p.angle) * p.speed * dragFactor +
          0.5 * _gravity * seconds * seconds * 0.55;
      final paint = Paint()..color = p.color.withValues(alpha: fade);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + p.spin * seconds * 0.4);
      final flip = math.cos(p.flip * seconds);
      if (p.round) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size * flip.abs().clamp(0.15, 1.0),
            height: p.size,
          ),
          paint,
        );
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size * flip.abs().clamp(0.15, 1.0),
            height: p.size * 1.6,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  /// Jiskry, které po oslavě pomalu stoupají kolem emblému.
  void _paintAmbient(Canvas canvas, Offset center) {
    final appear = _curve(t, 0.6, 0.85);
    if (appear <= 0) return;
    for (final p in fx.ambient) {
      final life = (idle * p.distance * 2 + p.phase) % 1.0;
      final pos =
          center +
          Offset(
            p.angle * 150 + math.sin(life * 6 + p.phase * 9) * 12,
            130 - life * 300,
          );
      final alpha = math.sin(life * math.pi) * appear * 0.9;
      final star = Paint()
        ..color = fx.tier.accent.withValues(alpha: alpha.clamp(0, 1));
      // Čtyřcípá hvězdička.
      final r = p.size * 1.6;
      canvas.drawPath(
        Path()
          ..moveTo(pos.dx, pos.dy - r * 2)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx + r * 2, pos.dy)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + r * 2)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx - r * 2, pos.dy)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - r * 2)
          ..close(),
        star,
      );
    }
  }

  @override
  bool shouldRepaint(_FxPainter old) => old.t != t || old.idle != idle;
}
