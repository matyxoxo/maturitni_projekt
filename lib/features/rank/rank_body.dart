import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'rank_body_data.dart';
import 'rank_engine.dart';
import 'rank_model.dart';

/// Kolečko s výřezem lidského těla, kde je zvýrazněný daný sval nebo
/// celá svalová skupina barvou ranku.
///
/// Obrysy svalů jsou z knihovny react-body-highlighter (MIT, viz
/// `rank_body_data.dart`). Výřez se vždy přiblíží na zvýrazněné svaly.
class MuscleBodyBadge extends StatelessWidget {
  const MuscleBodyBadge({
    super.key,
    required this.group,
    this.muscle,
    this.color,
    this.size = 52,
  });

  /// Zobrazovaná skupina (Arms, Legs, Back, Chest, Shoulders, Abs).
  final String group;

  /// Konkrétní podsval (Biceps, Lats…). Bez něj se zvýrazní celá skupina.
  final String? muscle;

  /// Barva zvýraznění – barva ranku. Bez ranku šedá.
  final Color? color;

  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppTheme.outline;
    final spec = _specFor(group, muscle);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tint.withValues(alpha: 0.12),
        border: Border.all(color: tint.withValues(alpha: 0.3)),
      ),
      child: ClipOval(
        child: CustomPaint(
          painter: _BodyPainter(spec: spec, color: tint),
        ),
      ),
    );
  }
}

// ============================================================
//  Co se v kterém kolečku zvýrazní
// ============================================================

class _Spec {
  _Spec(this.view, this.regions);

  /// 'front' nebo 'back'.
  final String view;

  /// Zvýrazněné svaly (klíče z [bodyMuscleShapes]).
  final List<String> regions;

  /// Čtvercový výřez těla (střed a polovina strany) kolem zvýrazněných svalů.
  late final _Viewport viewport = _Viewport.around(view, regions);
}

class _Viewport {
  const _Viewport(this.cx, this.cy, this.half);

  final double cx;
  final double cy;
  final double half;

  factory _Viewport.around(String view, List<String> regions) {
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = -double.infinity;
    var maxY = -double.infinity;
    for (final id in regions) {
      for (final poly in bodyMuscleShapes[view]![id] ?? const []) {
        for (var i = 0; i < poly.length; i += 2) {
          minX = math.min(minX, poly[i]);
          maxX = math.max(maxX, poly[i]);
          minY = math.min(minY, poly[i + 1]);
          maxY = math.max(maxY, poly[i + 1]);
        }
      }
    }
    if (minX == double.infinity) return const _Viewport(362, 724, 724);
    // Výřez je o třetinu větší než zvýrazněné svaly, aby zůstal kontext.
    final half = math
        .max(math.max(maxX - minX, maxY - minY) / 2 * 1.3 + 25, 140)
        .toDouble();
    return _Viewport((minX + maxX) / 2, (minY + maxY) / 2, half);
  }
}

final Map<String, _Spec> _groupSpecs = {
  'arms': _Spec('front', ['biceps', 'forearm']),
  'legs': _Spec('front', ['quadriceps', 'adductors', 'calves', 'tibialis']),
  'back': _Spec('back', ['trapezius', 'upper-back', 'lower-back']),
  'chest': _Spec('front', ['chest']),
  'shoulders': _Spec('front', ['deltoids']),
  'abs': _Spec('front', ['abs', 'obliques']),
};

final Map<String, _Spec> _muscleSpecs = {
  'biceps': _Spec('front', ['biceps']),
  'triceps': _Spec('back', ['triceps']),
  'forearms': _Spec('front', ['forearm']),
  'quadriceps': _Spec('front', ['quadriceps']),
  'hamstrings': _Spec('back', ['hamstring']),
  'glutes': _Spec('back', ['gluteal']),
  'calves': _Spec('back', ['calves']),
  'adductors': _Spec('front', ['adductors']),
  'abductors': _Spec('back', ['gluteal']),
  'lats': _Spec('back', ['upper-back']),
  'upperback': _Spec('back', ['upper-back', 'trapezius']),
  'lowerback': _Spec('back', ['lower-back']),
  'traps': _Spec('back', ['trapezius']),
  'chest': _Spec('front', ['chest']),
  'shoulders': _Spec('front', ['deltoids']),
  'abs': _Spec('front', ['abs', 'obliques']),
};

_Spec _specFor(String group, String? muscle) {
  final groupKey = group.toLowerCase();
  if (muscle == null) return _groupSpecs[groupKey]!;
  final key = muscle.toLowerCase().replaceAll(' ', '');
  return _muscleSpecs[key] ?? _groupSpecs[groupKey]!;
}

// ============================================================
//  Kreslení
// ============================================================

class _BodyPainter extends CustomPainter {
  _BodyPainter({required this.spec, required this.color});

  final _Spec spec;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final v = spec.viewport;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / (v.half * 2));
    canvas.translate(-v.cx, -v.cy);

    final shapes = bodyMuscleShapes[spec.view]!;
    final base = Paint()..color = AppTheme.overlay.withValues(alpha: 0.16);
    final fill = Paint()..color = color;
    final roundEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    for (final entry in shapes.entries) {
      final highlighted = spec.regions.contains(entry.key);
      for (final poly in entry.value) {
        final path = _bodyPath(poly);
        canvas.drawPath(path, highlighted ? fill : base);
        if (highlighted) canvas.drawPath(path, roundEdge);
      }
    }
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.spec != spec || old.color != color;
}

Path _bodyPath(List<double> xy) {
  final path = Path()..moveTo(xy[0], xy[1]);
  for (var i = 2; i < xy.length; i += 2) {
    path.lineTo(xy[i], xy[i + 1]);
  }
  return path..close();
}

// ============================================================
//  Celé tělo se všemi svaly obarvenými podle ranku
// ============================================================

/// Svaly na modelu těla -> (skupina, podsval v rank stromu).
const Map<String, List<(String, String)>> _frontMap = {
  'chest': [('Chest', 'Chest')],
  'deltoids': [('Shoulders', 'Shoulders')],
  'abs': [('Abs', 'Abs')],
  'obliques': [('Abs', 'Abs')],
  'biceps': [('Arms', 'Biceps')],
  'triceps': [('Arms', 'Triceps')],
  'forearm': [('Arms', 'Forearms')],
  'quadriceps': [('Legs', 'Quadriceps')],
  'adductors': [('Legs', 'Adductors')],
  'calves': [('Legs', 'Calves')],
  'tibialis': [('Legs', 'Calves')],
  'trapezius': [('Back', 'Traps')],
};

const Map<String, List<(String, String)>> _backMap = {
  'trapezius': [('Back', 'Traps')],
  'deltoids': [('Shoulders', 'Shoulders')],
  'upper-back': [('Back', 'Lats'), ('Back', 'Upper Back')],
  'lower-back': [('Back', 'Lower Back')],
  'triceps': [('Arms', 'Triceps')],
  'forearm': [('Arms', 'Forearms')],
  'gluteal': [('Legs', 'Glutes'), ('Legs', 'Abductors')],
  'hamstring': [('Legs', 'Hamstrings')],
  'adductors': [('Legs', 'Adductors')],
  'calves': [('Legs', 'Calves')],
};

/// Barva svalu na modelu = průměrný rank svalů, které na něj připadají.
Map<String, Color> _colorsFor(RankReport report, bool front) {
  final map = front ? _frontMap : _backMap;
  final colors = <String, Color>{};
  for (final entry in map.entries) {
    final points = <double>[];
    for (final (group, muscle) in entry.value) {
      final rank = report.muscleByName(group, muscle)?.rank;
      if (rank != null) points.add(rank.points);
    }
    if (points.isEmpty) continue;
    final avg = points.reduce((a, b) => a + b) / points.length;
    colors[entry.key] = RankValue(avg).tier.color;
  }
  return colors;
}

/// Celé tělo s tlačítkem pro otočení (zepředu / zezadu).
class RankBodyMap extends StatefulWidget {
  const RankBodyMap({super.key, required this.report});

  final RankReport report;

  @override
  State<RankBodyMap> createState() => _RankBodyMapState();
}

class _RankBodyMapState extends State<RankBodyMap> {
  bool _front = true;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(widget.report, _front);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.overlay.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _front = !_front),
              icon: const Icon(Icons.threesixty_rounded, size: 18),
              label: Text(_front ? 'Show back' : 'Show front'),
            ),
          ),
          SizedBox(
            height: 420,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: AspectRatio(
                key: ValueKey(_front),
                aspectRatio: kBodyCanvasWidth / kBodyCanvasHeight,
                child: CustomPaint(
                  painter: _MapPainter(
                    shapes: bodyMuscleShapes[_front ? 'front' : 'back']!,
                    colors: colors,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.shapes, required this.colors});

  final Map<String, List<List<double>>> shapes;
  final Map<String, Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / kBodyCanvasWidth);
    final base = Paint()..color = AppTheme.overlay.withValues(alpha: 0.14);

    for (final entry in shapes.entries) {
      final color = colors[entry.key];
      final fill = color == null ? base : (Paint()..color = color);
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = color ?? Colors.transparent;
      for (final poly in entry.value) {
        final path = _bodyPath(poly);
        canvas.drawPath(path, fill);
        if (color != null) canvas.drawPath(path, edge);
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.shapes != shapes || !_sameColors(old.colors, colors);

  bool _sameColors(Map<String, Color> a, Map<String, Color> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
