import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import 'calendar_logic.dart';
import 'muscle_chart_screen.dart' show formatChartDuration, formatChartVolume;
import 'profile_repository.dart';

enum _CalendarView {
  month('Month'),
  year('Year'),
  multiYear('Multi-year');

  const _CalendarView(this.label);
  final String label;
}

/// Kalendář tréninků: měsíce pod sebou, rok po měsících a přehled všech let.
///
/// Bez [userId] se ukáže kalendář přihlášeného uživatele.
class TrainingCalendarScreen extends ConsumerStatefulWidget {
  const TrainingCalendarScreen({super.key, this.userId});

  final String? userId;

  @override
  ConsumerState<TrainingCalendarScreen> createState() =>
      _TrainingCalendarScreenState();
}

class _TrainingCalendarScreenState
    extends ConsumerState<TrainingCalendarScreen> {
  _CalendarView _view = _CalendarView.month;

  String get _userId {
    final id = widget.userId;
    if (id != null && id.isNotEmpty) return id;
    return Supabase.instance.client.auth.currentUser?.id ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(workoutHistoryProvider(_userId));

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: _ViewSwitch(
              value: _view,
              onChanged: (view) => setState(() => _view = view),
            ),
          ),
          Expanded(
            child: historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(
                  friendlyError(err),
                  style: TextStyle(color: AppTheme.textMuted),
                ),
              ),
              data: (entries) => RefreshIndicator(
                color: AppTheme.accent,
                backgroundColor: AppTheme.surfaceHigh,
                onRefresh: () async =>
                    ref.invalidate(workoutHistoryProvider(_userId)),
                child: switch (_view) {
                  _CalendarView.month => _SingleMonth(entries: entries),
                  _CalendarView.year => _MonthList(entries: entries),
                  _CalendarView.multiYear => _MultiYear(entries: entries),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Přepínač pohledů
// ============================================================

class _ViewSwitch extends StatelessWidget {
  const _ViewSwitch({required this.value, required this.onChanged});

  final _CalendarView value;
  final ValueChanged<_CalendarView> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.overlay.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          for (final view in _CalendarView.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(view),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: view == value ? AppTheme.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      view.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: view == value
                            ? Colors.white
                            : AppTheme.textMuted,
                      ),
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

// ============================================================
//  Barvy a buňky dnů
// ============================================================

/// Barva zvýrazněného dne podle počtu workoutů (1 = střední, 2+ = výrazná).
Color _trainedColor(int count) =>
    count >= 2 ? AppTheme.accentBright : AppTheme.accent;

Color get _emptyCell => AppTheme.overlay.withValues(alpha: 0.06);

// ============================================================
//  Pohled: jeden měsíc (šipky nebo přejetí do stran)
// ============================================================

class _SingleMonth extends StatefulWidget {
  const _SingleMonth({required this.entries});

  final List<WorkoutHistoryEntry> entries;

  @override
  State<_SingleMonth> createState() => _SingleMonthState();
}

class _SingleMonthState extends State<_SingleMonth> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  /// Nejstarší měsíc, na který se dá přejít.
  DateTime get _earliest => calendarMonths(
    widget.entries.map((e) => e.createdAt),
    DateTime.now(),
  ).last;

  DateTime get _latest => DateTime(DateTime.now().year, DateTime.now().month);

  bool get _canGoBack => _month.isAfter(_earliest);
  bool get _canGoForward => _month.isBefore(_latest);

  void _go(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    if (next.isBefore(_earliest) || next.isAfter(_latest)) return;
    setState(() => _month = next);
  }

  @override
  Widget build(BuildContext context) {
    final counts = workoutDayCounts(widget.entries);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity > 250) _go(-1); // přejetí doprava = starší měsíc
        if (velocity < -250) _go(1);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: KeyedSubtree(
              key: ValueKey(_month),
              child: _MonthCard(
                month: _month,
                counts: counts,
                entries: widget.entries,
                showNavigation: true,
                onPrevious: _canGoBack ? () => _go(-1) : null,
                onNext: _canGoForward ? () => _go(1) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Pohled: všechny měsíce pod sebou (pohled Year)
// ============================================================

class _MonthList extends StatelessWidget {
  const _MonthList({required this.entries});

  final List<WorkoutHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final counts = workoutDayCounts(entries);
    final months = calendarMonths(
      entries.map((e) => e.createdAt),
      DateTime.now(),
    );

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      itemCount: months.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _MonthCard(month: months[index], counts: counts, entries: entries),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({
    required this.month,
    required this.counts,
    required this.entries,
    this.onPrevious,
    this.onNext,
    this.showNavigation = false,
  });

  final DateTime month;
  final Map<DateTime, int> counts;
  final List<WorkoutHistoryEntry> entries;

  /// Šipky v hlavičce (jen u pohledu s jedním měsícem). `null` = vypnutá.
  final bool showNavigation;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final total = workoutsInMonth(counts, month.year, month.month);
    final blanks = leadingBlanks(month.year, month.month);
    final days = daysInMonth(month.year, month.month);
    final rows = ((blanks + days) / 7).ceil();
    final today = dayOf(DateTime.now());

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.overlay.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                if (showNavigation)
                  IconButton(
                    key: const ValueKey('prev-month'),
                    onPressed: onPrevious,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: showNavigation
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${kMonthNames[month.month - 1]} ${month.year}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (showNavigation) const SizedBox(height: 2),
                      if (showNavigation)
                        Text(
                          _countLabel(total),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: total == 0
                                ? AppTheme.textMuted
                                : AppTheme.accentBright,
                          ),
                        ),
                    ],
                  ),
                ),
                if (showNavigation)
                  IconButton(
                    key: const ValueKey('next-month'),
                    onPressed: onNext,
                    icon: const Icon(Icons.chevron_right_rounded),
                  )
                else
                  Text(
                    _countLabel(total),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: total == 0
                          ? AppTheme.textMuted
                          : AppTheme.accentBright,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final label in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _buildCell(
                      context,
                      row * 7 + col - blanks + 1,
                      days,
                      today,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    int dayNumber,
    int daysInThisMonth,
    DateTime today,
  ) {
    if (dayNumber < 1 || dayNumber > daysInThisMonth) {
      return const AspectRatio(aspectRatio: 1, child: SizedBox.shrink());
    }
    final date = DateTime(month.year, month.month, dayNumber);
    final count = counts[date] ?? 0;
    final trained = count > 0;
    final isToday = date == today;
    final isFuture = date.isAfter(today);

    return AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: GestureDetector(
          onTap: trained
              ? () => _showDaySheet(context, date, entriesOnDay(entries, date))
              : null,
          child: Container(
            key: trained ? ValueKey('trained-${_dateKey(date)}') : null,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: trained ? _trainedColor(count) : Colors.transparent,
              border: isToday
                  ? Border.all(
                      color: trained ? Colors.white : AppTheme.accentBright,
                      width: 1.6,
                    )
                  : null,
            ),
            child: Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 13,
                fontWeight: trained ? FontWeight.w800 : FontWeight.w500,
                color: trained
                    ? Colors.white
                    : isFuture
                    ? AppTheme.overlay.withValues(alpha: 0.25)
                    : AppTheme.overlay.withValues(alpha: 0.75),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _countLabel(int total) =>
    total == 0 ? 'No workouts' : '$total workout${total == 1 ? '' : 's'}';

String _dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

void _showDaySheet(
  BuildContext context,
  DateTime day,
  List<WorkoutHistoryEntry> workouts,
) {
  showModalBottomSheet<void>(
    context: context,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${kMonthNames[day.month - 1]} ${day.day}, ${day.year}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final workout in workouts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.fitness_center_rounded,
                      size: 18,
                      color: AppTheme.accentBright,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${workout.createdAt.hour.toString().padLeft(2, '0')}:'
                      '${workout.createdAt.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        [
                          if (workout.durationSeconds != null)
                            formatChartDuration(workout.durationSeconds!),
                          if (workout.volumeKg > 0)
                            formatChartVolume(workout.volumeKg),
                        ].join('  •  '),
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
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

// ============================================================
//  Pohled: všechna léta najednou (heatmapa)
// ============================================================

class _MultiYear extends StatelessWidget {
  const _MultiYear({required this.entries});

  final List<WorkoutHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final counts = workoutDayCounts(entries);
    final years = calendarYears(
      entries.map((e) => e.createdAt),
      DateTime.now(),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.overlay.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final year in years) ...[
                if (year != years.first) const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$year',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${workoutsInYear(counts, year)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accentBright,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _YearHeatmap(year: year, counts: counts),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Heatmapa jednoho roku: sloupec = týden, řádek = den v týdnu.
class _YearHeatmap extends StatelessWidget {
  const _YearHeatmap({required this.year, required this.counts});

  final int year;
  final Map<DateTime, int> counts;

  @override
  Widget build(BuildContext context) {
    final weeks = yearWeeks(year);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 2.0;
        final cell =
            (constraints.maxWidth - gap * (weeks.length - 1)) / weeks.length;
        final height = cell * 7 + gap * 6;
        final starts = monthStartColumns(year);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Zkratky měsíců nad sloupcem, kde měsíc začíná.
            SizedBox(
              width: constraints.maxWidth,
              height: 15,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var m = 0; m < 12; m++)
                    Positioned(
                      left: starts[m] * (cell + gap),
                      top: 0,
                      child: Text(
                        kMonthShortNames[m],
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: constraints.maxWidth,
              height: height,
              child: CustomPaint(
                painter: _HeatmapPainter(
                  weeks: weeks,
                  counts: counts,
                  cell: cell,
                  gap: gap,
                  today: dayOf(DateTime.now()),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.weeks,
    required this.counts,
    required this.cell,
    required this.gap,
    required this.today,
  });

  final List<List<DateTime?>> weeks;
  final Map<DateTime, int> counts;
  final double cell;
  final double gap;
  final DateTime today;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(cell * 0.3);
    for (var w = 0; w < weeks.length; w++) {
      for (var d = 0; d < 7; d++) {
        final date = weeks[w][d];
        if (date == null) continue;
        final count = counts[date] ?? 0;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * (cell + gap), d * (cell + gap), cell, cell),
          radius,
        );
        canvas.drawRRect(
          rect,
          Paint()..color = count > 0 ? _trainedColor(count) : _emptyCell,
        );
        if (date == today) {
          canvas.drawRRect(
            rect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = AppTheme.ink,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.counts != counts || old.weeks != weeks || old.cell != cell;
}
