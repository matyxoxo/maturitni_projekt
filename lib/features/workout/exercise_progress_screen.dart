import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/set_type.dart';
import '../../core/theme.dart';
import 'exercise_history.dart';
import 'records_repository.dart';
import 'records_widgets.dart';

/// Otevre detail cviku (gif, graf pokroku, rekordy, historie).
///
/// Vola se odevsad, kde uzivatel klepne na cvik – knihovna, trenink, historie.
void openExerciseDetail(
  BuildContext context, {
  required String name,
  String? gifUrl,
  String? subtitle,
}) {
  final query = <String, String>{
    'name': name,
    'gif': ?gifUrl,
    if (subtitle != null && subtitle.isNotEmpty) 'sub': subtitle,
  };
  context.push(
    Uri(path: '/exercise-progress', queryParameters: query).toString(),
  );
}

/// Detail cviku: gif, graf pokroku, osobni rekordy a historie.
class ExerciseProgressScreen extends ConsumerStatefulWidget {
  const ExerciseProgressScreen({
    super.key,
    required this.exerciseName,
    this.gifUrl,
    this.subtitle,
  });

  final String exerciseName;
  final String? gifUrl;
  final String? subtitle;

  @override
  ConsumerState<ExerciseProgressScreen> createState() =>
      _ExerciseProgressScreenState();
}

class _ExerciseProgressScreenState
    extends ConsumerState<ExerciseProgressScreen> {
  ProgressMetric? _metric;

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(exerciseSessionsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.exerciseName, overflow: TextOverflow.ellipsis),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Summary'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: sessionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(friendlyError(err))),
          data: (all) {
            final sessions =
                all[exerciseRecordKey(widget.exerciseName)] ??
                const <ExerciseSession>[];
            return TabBarView(
              children: [
                _SummaryTab(
                  name: widget.exerciseName,
                  gifUrl: widget.gifUrl,
                  subtitle: widget.subtitle,
                  sessions: sessions,
                  metric: _metric,
                  onMetricChanged: (m) => setState(() => _metric = m),
                ),
                _HistoryTab(
                  name: widget.exerciseName,
                  gifUrl: widget.gifUrl,
                  sessions: sessions,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, this.gifUrl, this.subtitle});

  final String name;
  final String? gifUrl;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 220,
              width: double.infinity,
              color: AppTheme.surface,
              child: gifUrl == null
                  ? const Icon(
                      Icons.fitness_center_rounded,
                      size: 56,
                      color: AppTheme.textMuted,
                    )
                  : Image.network(
                      gifUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.fitness_center_rounded,
                        size: 56,
                        color: AppTheme.textMuted,
                      ),
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                          ? child
                          : const Center(child: CircularProgressIndicator()),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
          ),
        ],
      ],
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Text(
        'No history yet. Finish a workout with this exercise '
        'and your progress and records will show up here.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.textMuted),
      ),
    );
  }
}

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({
    required this.name,
    required this.gifUrl,
    required this.subtitle,
    required this.sessions,
    required this.metric,
    required this.onMetricChanged,
  });

  final String name;
  final String? gifUrl;
  final String? subtitle;
  final List<ExerciseSession> sessions;
  final ProgressMetric? metric;
  final ValueChanged<ProgressMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final metrics = availableMetrics(sessions);
    final selected = metrics.contains(metric)
        ? metric
        : (metrics.isEmpty ? null : metrics.first);
    final points = selected == null
        ? const <ProgressPoint>[]
        : progressPoints(sessions, selected);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _Header(name: name, gifUrl: gifUrl, subtitle: subtitle),
        const SizedBox(height: 20),
        if (sessions.isEmpty)
          const _EmptyHistory()
        else ...[
          if (selected != null) ...[
            _Section(
              title: 'Progress',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final m in metrics)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(m.label),
                              selected: m == selected,
                              onSelected: (_) => onMetricChanged(m),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ProgressLineChart(
                    key: ValueKey(selected),
                    points: points,
                    metric: selected,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          _Section(
            title: 'Personal records',
            child: _RecordsTable(records: PersonalRecords.from(sessions)),
          ),
        ],
      ],
    );
  }
}

/// Karta History: vsechny treninky s timto cvikem, nejnovejsi nahore.
class _HistoryTab extends StatelessWidget {
  const _HistoryTab({
    required this.name,
    required this.gifUrl,
    required this.sessions,
  });

  final String name;
  final String? gifUrl;
  final List<ExerciseSession> sessions;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return const Padding(padding: EdgeInsets.all(16), child: _EmptyHistory());
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: sessions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _SessionCard(
        name: name,
        gifUrl: gifUrl,
        session: sessions[sessions.length - 1 - i],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _RecordsTable extends StatelessWidget {
  const _RecordsTable({required this.records});

  final PersonalRecords records;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, PersonalRecord?, String)>[
      ('Heaviest weight', records.heaviestWeight, 'kg'),
      ('Best 1RM', records.bestOneRm, 'kg'),
      ('Best set volume', records.bestSetVolume, 'kg'),
      ('Best session volume', records.bestSessionVolume, 'kg'),
      if (records.heaviestWeight == null)
        ('Best reps', records.bestReps, 'reps'),
    ].where((row) => row.$2 != null).toList();

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.06)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 18,
                  color: kRecordGold,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rows[i].$1,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatShortDate(rows[i].$2!.date.toLocal()),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${formatNumber(rows[i].$2!.value)} ${rows[i].$3}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// "82.5" / "80" – bez zbytecne desetinne casti.
String formatNumber(double value) {
  final rounded = (value * 10).round() / 10;
  return rounded == rounded.truncateToDouble()
      ? '${rounded.toInt()}'
      : '$rounded';
}

String formatShortDate(DateTime date) =>
    '${date.day}.${date.month}.${date.year}';

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.name,
    required this.gifUrl,
    required this.session,
  });

  final String name;
  final String? gifUrl;
  final ExerciseSession session;

  @override
  Widget build(BuildContext context) {
    final sets = session.sets;
    final showWeight = sets.any((s) => s.rawWeightKg > 0);
    final showReps = sets.any((s) => s.reps > 0);
    final showDuration = sets.any((s) => (s.durationSeconds ?? 0) > 0);
    final showDistance = sets.any((s) => (s.distanceMeters ?? 0) > 0);

    const headStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: AppTheme.textMuted,
      letterSpacing: 0.5,
    );

    Widget cell(String text, {bool head = false}) => SizedBox(
      width: 70,
      child: Center(
        child: Text(
          text,
          style: head
              ? headStyle
              : const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );

    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/history/${session.workoutId}'),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: gifUrl == null
                          ? const ColoredBox(
                              color: AppTheme.surfaceHigh,
                              child: Icon(
                                Icons.fitness_center_rounded,
                                size: 20,
                                color: AppTheme.textMuted,
                              ),
                            )
                          : Image.network(
                              gifUrl!,
                              fit: BoxFit.cover,
                              cacheWidth:
                                  (44 * MediaQuery.devicePixelRatioOf(context))
                                      .round(),
                              errorBuilder: (_, _, _) => const ColoredBox(
                                color: AppTheme.surfaceHigh,
                                child: Icon(
                                  Icons.fitness_center_rounded,
                                  size: 20,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          formatShortDate(session.date.toLocal()),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const SizedBox(
                    width: 44,
                    child: Center(child: Text('SET', style: headStyle)),
                  ),
                  if (showWeight) cell('KG', head: true),
                  if (showReps) cell('REPS', head: true),
                  if (showDuration) cell('TIME', head: true),
                  if (showDistance) cell('KM', head: true),
                ],
              ),
              for (var i = 0; i < sets.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      _SetBadge(type: sets[i].setType, number: i + 1),
                      if (showWeight)
                        cell(
                          sets[i].rawWeightKg > 0
                              ? formatNumber(sets[i].rawWeightKg)
                              : '–',
                        ),
                      if (showReps)
                        cell(sets[i].reps > 0 ? '${sets[i].reps}' : '–'),
                      if (showDuration)
                        cell(
                          (sets[i].durationSeconds ?? 0) > 0
                              ? '${sets[i].durationSeconds}s'
                              : '–',
                        ),
                      if (showDistance)
                        cell(
                          (sets[i].distanceMeters ?? 0) > 0
                              ? formatNumber(sets[i].distanceMeters!)
                              : '–',
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Krouzek s cislem serie (W / F / D u specialnich typu).
class _SetBadge extends StatelessWidget {
  const _SetBadge({required this.type, required this.number});

  final String type;
  final int number;

  @override
  Widget build(BuildContext context) {
    final special = type != SetType.normal;
    final color = switch (type) {
      SetType.warmup => AppTheme.cyan,
      SetType.failure => AppTheme.danger,
      SetType.dropSet => AppTheme.accentBright,
      _ => Theme.of(context).colorScheme.onSurface,
    };
    return SizedBox(
      width: 44,
      child: Center(
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: special ? color.withValues(alpha: 0.14) : null,
            border: Border.all(
              color: special
                  ? color.withValues(alpha: 0.55)
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Text(
            SetType.indicator(type, number),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: special ? color : null,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
//  Carovy graf
// ============================================================

/// Jednoduchy carovy graf; tahnutim prstem se vybira bod.
class ProgressLineChart extends StatefulWidget {
  const ProgressLineChart({
    super.key,
    required this.points,
    required this.metric,
  });

  final List<ProgressPoint> points;
  final ProgressMetric metric;

  @override
  State<ProgressLineChart> createState() => _ProgressLineChartState();
}

class _ProgressLineChartState extends State<ProgressLineChart> {
  int? _selected;

  void _select(double dx, double width) {
    final n = widget.points.length;
    if (n == 0) return;
    final index = n == 1
        ? 0
        : (((dx - ProgressChartPainter.leftPad) /
                      (width - ProgressChartPainter.leftPad - 12)) *
                  (n - 1))
              .round()
              .clamp(0, n - 1);
    setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    if (points.isEmpty) return const SizedBox(height: 200);

    final selected = _selected?.clamp(0, points.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _select(d.localPosition.dx, constraints.maxWidth),
        onHorizontalDragUpdate: (d) =>
            _select(d.localPosition.dx, constraints.maxWidth),
        child: CustomPaint(
          size: Size(constraints.maxWidth, 220),
          painter: ProgressChartPainter(
            points: points,
            selected: selected,
            unit: widget.metric.unit,
          ),
        ),
      ),
    );
  }
}

class ProgressChartPainter extends CustomPainter {
  ProgressChartPainter({
    required this.points,
    required this.selected,
    this.unit = '',
  });

  final List<ProgressPoint> points;

  /// Vybrany bod; u nej se ukaze hodnota a datum.
  final int? selected;
  final String unit;

  static const leftPad = 40.0;
  static const _rightPad = 12.0;
  static const _topPad = 12.0;
  static const _bottomPad = 22.0;

  /// Rozsah osy Y s malou rezervou, aby se cara nelepila na okraj.
  static (double, double) axisRange(List<ProgressPoint> points) {
    final values = points.map((p) => p.value);
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    if (hi == lo) {
      final pad = hi == 0 ? 1.0 : hi * 0.1;
      return (math.max(0, lo - pad), hi + pad);
    }
    final pad = (hi - lo) * 0.12;
    return (math.max(0, lo - pad), hi + pad);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      leftPad,
      _topPad,
      size.width - _rightPad,
      size.height - _bottomPad,
    );
    final (lo, hi) = axisRange(points);

    Offset at(int i) {
      final x = points.length == 1
          ? plot.center.dx
          : plot.left + plot.width * i / (points.length - 1);
      final y = plot.bottom - plot.height * (points[i].value - lo) / (hi - lo);
      return Offset(x, y);
    }

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = plot.bottom - plot.height * i / 3;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(
        canvas,
        _label(lo + (hi - lo) * i / 3),
        Offset(0, y - 7),
        maxWidth: leftPad - 6,
        align: TextAlign.right,
      );
    }

    final line = Path();
    for (var i = 0; i < points.length; i++) {
      final p = at(i);
      i == 0 ? line.moveTo(p.dx, p.dy) : line.lineTo(p.dx, p.dy);
    }

    if (points.length > 1) {
      final area = Path.from(line)
        ..lineTo(plot.right, plot.bottom)
        ..lineTo(plot.left, plot.bottom)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.accent.withValues(alpha: 0.3),
              AppTheme.accent.withValues(alpha: 0),
            ],
          ).createShader(plot),
      );
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = AppTheme.accent,
      );
    }

    for (var i = 0; i < points.length; i++) {
      final isSelected = i == selected;
      if (!isSelected && points.length > 30) continue;
      canvas.drawCircle(
        at(i),
        isSelected ? 6 : 3.5,
        Paint()..color = isSelected ? Colors.white : AppTheme.accent,
      );
    }

    // Osa X: jen orientacni data (max. 3), presne datum je v bubline.
    final count = math.min(3, points.length);
    final indexes = <int>{
      for (var k = 0; k < count; k++)
        count == 1 ? 0 : (k * (points.length - 1) / (count - 1)).round(),
    };
    final spansYears =
        points.last.date.difference(points.first.date).inDays > 300;
    for (final i in indexes) {
      final date = points[i].date.toLocal();
      final text = spansYears
          ? '${date.month}/${date.year % 100}'
          : '${date.day}.${date.month}.';
      _text(
        canvas,
        text,
        Offset((at(i).dx - 25).clamp(0, size.width - 50), size.height - 16),
        maxWidth: 50,
        align: TextAlign.center,
      );
    }

    final chosen = selected;
    if (chosen != null) _bubble(canvas, size, at(chosen), points[chosen], plot);
  }

  /// Bublina s hodnotou a datem u vybraneho bodu.
  void _bubble(
    Canvas canvas,
    Size size,
    Offset anchor,
    ProgressPoint point,
    Rect plot,
  ) {
    final date = point.date.toLocal();
    final value = '${formatNumber(point.value)}${unit.isEmpty ? '' : ' $unit'}';
    final painter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      text: TextSpan(
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          TextSpan(
            text: '\n${date.day}.${date.month}.${date.year}',
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      ),
    )..layout();

    const pad = 8.0;
    final w = painter.width + pad * 2;
    final h = painter.height + pad * 2;
    final above = anchor.dy - h - 12 >= 0;
    final top = above ? anchor.dy - h - 12 : anchor.dy + 12;
    final left = (anchor.dx - w / 2).clamp(0.0, size.width - w);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, w, h),
      const Radius.circular(10),
    );
    canvas.drawRRect(rect, Paint()..color = AppTheme.surfaceHighest);
    canvas.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    painter.paint(canvas, Offset(left + pad, top + pad));
  }

  static String _label(double v) =>
      v >= 100 ? '${v.round()}' : '${(v * 10).round() / 10}';

  void _text(
    Canvas canvas,
    String text,
    Offset offset, {
    double maxWidth = 80,
    TextAlign align = TextAlign.left,
  }) {
    final painter =
        TextPainter(
          text: TextSpan(
            text: text,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          textAlign: align,
          textDirection: TextDirection.ltr,
        )..layout(
          minWidth: align == TextAlign.left ? 0 : maxWidth,
          maxWidth: maxWidth,
        );
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(ProgressChartPainter old) =>
      old.points != points || old.selected != selected;
}
