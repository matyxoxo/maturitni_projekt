import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import 'muscle_chart_data.dart';

/// Pavučina: v kterých svalových skupinách trénuješ nejvíc (počet sérií)
/// oproti předchozímu období, a souhrn tréninků za období.
class MuscleChartScreen extends ConsumerStatefulWidget {
  const MuscleChartScreen({super.key});

  @override
  ConsumerState<MuscleChartScreen> createState() => _MuscleChartScreenState();
}

class _MuscleChartScreenState extends ConsumerState<MuscleChartScreen> {
  MuscleChartPeriod _period = MuscleChartPeriod.threeMonths;

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(muscleChartProvider(_period));

    return Scaffold(
      appBar: AppBar(title: const Text('Muscle chart')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _PeriodPicker(
            value: _period,
            onChanged: (period) => setState(() => _period = period),
          ),
          const SizedBox(height: 12),
          dataAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 120),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 80),
              child: Center(
                child: Text(
                  friendlyError(err),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
              ),
            ),
            data: (data) => _Content(data: data),
          ),
        ],
      ),
    );
  }
}

class _PeriodPicker extends StatelessWidget {
  const _PeriodPicker({required this.value, required this.onChanged});

  final MuscleChartPeriod value;
  final ValueChanged<MuscleChartPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<MuscleChartPeriod>(
      initialValue: value,
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final period in MuscleChartPeriod.values)
          PopupMenuItem(value: period, child: Text(period.label)),
      ],
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value.label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.data});

  final MuscleChartData data;

  @override
  Widget build(BuildContext context) {
    final current = data.current;
    final previous = data.previous;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: RadarPainter(
                  labels: kMuscleChartGroups,
                  current: [
                    for (final g in kMuscleChartGroups)
                      current.setsFor(g).toDouble(),
                  ],
                  previous: [
                    for (final g in kMuscleChartGroups)
                      previous.setsFor(g).toDouble(),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 4, bottom: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _LegendDot(color: AppTheme.accent, label: 'Current'),
              SizedBox(width: 14),
              _LegendDot(color: Color(0xFF8E96A3), label: 'Previous'),
            ],
          ),
        ),
        if (data.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'No workouts in this period yet. Log a workout and your '
              'muscle balance will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMuted, height: 1.4),
            ),
          ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Workouts',
                  value: '${current.workouts}',
                  delta: current.workouts - previous.workouts,
                  formatDelta: (d) => '${d.abs()}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Duration',
                  value: formatChartDuration(current.durationSeconds),
                  delta: current.durationSeconds - previous.durationSeconds,
                  formatDelta: (d) => formatChartDuration(d.abs()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Volume',
                  value: formatChartVolume(current.volumeKg),
                  delta: (current.volumeKg - previous.volumeKg).round(),
                  formatDelta: (d) => formatChartVolume(d.abs().toDouble()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Sets',
                  value: '${current.sets}',
                  delta: current.sets - previous.sets,
                  formatDelta: (d) => '${d.abs()}',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.delta,
    required this.formatDelta,
  });

  final String title;
  final String value;

  /// Rozdíl oproti předchozímu období (kladný = víc).
  final int delta;
  final String Function(int) formatDelta;

  @override
  Widget build(BuildContext context) {
    final up = delta > 0;
    final down = delta < 0;
    final color = up ? AppTheme.success : AppTheme.textMuted;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (up || down)
                Icon(
                  up
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 15,
                  color: color,
                ),
              if (up || down) const SizedBox(width: 3),
              Flexible(
                child: Text(
                  up || down ? formatDelta(delta) : 'No change',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: color),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Formátování
// ============================================================

/// `59h 11min`, `45min`, `0min`.
String formatChartDuration(int seconds) {
  final minutes = seconds ~/ 60;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}min';
  return '${h}h ${m}min';
}

/// `316k kg`, `24k kg`, `4.2k kg`, `850 kg`.
String formatChartVolume(double kg) {
  if (kg >= 10000) return '${(kg / 1000).round()}k kg';
  if (kg >= 1000) return '${(kg / 1000).toStringAsFixed(1)}k kg';
  return '${kg.round()} kg';
}

/// Nejmenší „pěkné“ maximum osy, do kterého se hodnoty vejdou.
double niceAxisMax(double maxValue) {
  if (maxValue <= 4) return 4;
  final magnitude = math.pow(10, (math.log(maxValue) / math.ln10).floor());
  for (final step in [1, 2, 2.5, 5, 10]) {
    final candidate = step * magnitude;
    if (candidate >= maxValue) return candidate.toDouble();
  }
  return (10 * magnitude).toDouble();
}

// ============================================================
//  Pavučina
// ============================================================

class RadarPainter extends CustomPainter {
  RadarPainter({
    required this.labels,
    required this.current,
    required this.previous,
  }) : assert(
         labels.length == current.length && labels.length == previous.length,
       );

  final List<String> labels;
  final List<double> current;
  final List<double> previous;

  static const _rings = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 46;
    final axisMax = niceAxisMax(
      [...current, ...previous].fold<double>(0, math.max),
    );

    Offset point(int i, double fraction) {
      final angle = -math.pi / 2 + i * 2 * math.pi / n;
      return center +
          Offset(math.cos(angle), math.sin(angle)) * (radius * fraction);
    }

    Path polygon(double Function(int) fraction) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = point(i, fraction(i));
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.12);

    for (var ring = 1; ring <= _rings; ring++) {
      canvas.drawPath(polygon((_) => ring / _rings), grid);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, point(i, 1), grid);
    }

    void drawSeries(List<double> values, Color color, {required double fill}) {
      final path = polygon((i) => (values[i] / axisMax).clamp(0.0, 1.0));
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: fill));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }

    drawSeries(previous, const Color(0xFF8E96A3), fill: 0.18);
    drawSeries(current, AppTheme.accent, fill: 0.32);

    for (var i = 0; i < n; i++) {
      final painter = TextPainter(
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        text: TextSpan(
          children: [
            TextSpan(
              text: labels[i],
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
              ),
            ),
            TextSpan(
              text: '\n${current[i].round()} sets',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      )..layout();
      final anchor = point(i, 1) + (point(i, 1) - center) / radius * 24;
      painter.paint(
        canvas,
        anchor - Offset(painter.width / 2, painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(RadarPainter old) =>
      old.current != current || old.previous != previous;
}
