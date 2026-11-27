import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import 'rest_timer_provider.dart';

/// Otevre picker delky odpocinku a vrati zvolene sekundy (0 = Off),
/// nebo `null`, kdyz uzivatel sheet zavre bez potvrzeni.
Future<int?> showRestTimerSheet(
  BuildContext context, {
  required int seconds,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => RestTimerSheet(initialSeconds: seconds),
  );
}

/// Radek "Rest timer  1:30 >" – tlacitko pro nastaveni odpocinku u cviku.
///
/// Pouziva se v aktivnim workoutu i v builderu rutiny.
class RestTimerSettingRow extends StatelessWidget {
  const RestTimerSettingRow({
    super.key,
    required this.seconds,
    required this.onTap,
  });

  /// Nastavena delka odpocinku; 0 = vypnuto.
  final int seconds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = seconds > 0;
    final radius = BorderRadius.circular(10);

    return Material(
      color: Colors.white.withValues(alpha: 0.03),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.timer_outlined,
                size: 16,
                color: enabled ? AppTheme.accentBright : AppTheme.textMuted,
              ),
              const SizedBox(width: 7),
              const Text(
                'Rest timer',
                style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
              ),
              const Spacer(),
              Text(
                enabled ? formatDuration(seconds) : 'Off',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: enabled ? AppTheme.accentBright : AppTheme.textMuted,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppTheme.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Casovac jednoho cviku v jeho karte.
///
/// Kdyz nic nebezi, ukaze tlacitko s nastavenou delkou. Po dokonceni serie
/// se zmeni na zivy odecty s -15 s / +15 s a preskocenim.
class ExerciseRestTimer extends ConsumerWidget {
  const ExerciseRestTimer({
    super.key,
    required this.exerciseIndex,
    required this.restSeconds,
    required this.onChanged,
  });

  final int exerciseIndex;

  /// Nastavena delka odpocinku pro tento cvik; 0 = vypnuto.
  final int restSeconds;

  /// Vola se po potvrzeni nove delky v pickeru.
  final ValueChanged<int> onChanged;

  Future<void> _edit(BuildContext context) async {
    final picked = await showRestTimerSheet(context, seconds: restSeconds);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(restTimerProvider);
    if (timer.isRunningFor(exerciseIndex)) {
      final controller = ref.read(restTimerProvider.notifier);
      return _RunningRestTimer(
        timer: timer,
        onRemoveTime: () => controller.addSeconds(-15),
        onAddTime: () => controller.addSeconds(15),
        onSkip: controller.skip,
      );
    }
    return RestTimerSettingRow(
      seconds: restSeconds,
      onTap: () => _edit(context),
    );
  }
}

/// Zivy odecty odpocinku u cviku.
class _RunningRestTimer extends StatelessWidget {
  const _RunningRestTimer({
    required this.timer,
    required this.onRemoveTime,
    required this.onAddTime,
    required this.onSkip,
  });

  final RestTimerState timer;
  final VoidCallback onRemoveTime;
  final VoidCallback onAddTime;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 2, 6),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.40)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.timer_rounded,
            size: 17,
            color: AppTheme.accentBright,
          ),
          const SizedBox(width: 7),
          SizedBox(
            width: 48,
            child: Text(
              formatDuration(timer.remainingSeconds),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: timer.progress,
                minHeight: 6,
                backgroundColor: AppTheme.surfaceHighest,
                color: AppTheme.accentBright,
              ),
            ),
          ),
          _TimeButton(label: '-15', onTap: onRemoveTime),
          _TimeButton(label: '+15', onTap: onAddTime),
          IconButton(
            onPressed: onSkip,
            tooltip: 'Skip rest',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.close_rounded,
              size: 17,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 30),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        foregroundColor: AppTheme.accentBright,
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }
}

/// Vyber delky odpocinku – posuvnik + rychle volby (5 s az 5 min).
class RestTimerSheet extends StatefulWidget {
  const RestTimerSheet({super.key, required this.initialSeconds});

  final int initialSeconds;

  @override
  State<RestTimerSheet> createState() => _RestTimerSheetState();
}

class _RestTimerSheetState extends State<RestTimerSheet> {
  static const _presets = [0, 30, 45, 60, 90, 120, 180, 300];

  late int _seconds = _clamp(widget.initialSeconds);

  static int _clamp(int value) =>
      value < 0 ? 0 : (value > kMaxRestSeconds ? kMaxRestSeconds : value);

  void _set(int value) {
    setState(() => _seconds = _clamp(value));
  }

  String _label(int seconds) =>
      seconds == 0 ? 'Off' : formatDuration(seconds);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Rest timer',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              const Text(
                'Starts automatically after every set of this exercise.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 16),
              Text(
                _label(_seconds),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  height: 1,
                ),
              ),
              Slider(
                value: _seconds.toDouble(),
                min: 0,
                max: kMaxRestSeconds.toDouble(),
                divisions: kMaxRestSeconds ~/ 5,
                label: _label(_seconds),
                onChanged: (value) => _set(value.round()),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final preset in _presets)
                    ChoiceChip(
                      label: Text(_label(preset)),
                      selected: _seconds == preset,
                      onSelected: (_) => _set(preset),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(context, _seconds),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
