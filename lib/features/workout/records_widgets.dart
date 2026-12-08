import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'records_repository.dart';

/// Mini medaile s popiskem druhu rekordu (Weight / Volume / 1RM / Reps).
///
/// Jedna serie muze mit az ctyri tyto odznaky pod sebou.
class RecordBadge extends StatelessWidget {
  const RecordBadge({super.key, required this.type});

  final RecordType type;

  Color get _color => switch (type) {
    RecordType.weight => const Color(0xFFFFC24B),
    RecordType.volume => AppTheme.cyan,
    RecordType.oneRm => const Color(0xFFC08CFF),
    RecordType.reps => const Color(0xFF5EE29A),
  };

  @override
  Widget build(BuildContext context) {
    final color = _color;

    return Tooltip(
      message: '${type.label} record',
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 2, 8, 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.38)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withValues(alpha: 0.62)],
                ),
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                size: 11,
                color: Colors.black.withValues(alpha: 0.78),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              type.label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.1,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rada medaili u jedne serie.
class RecordBadges extends StatelessWidget {
  const RecordBadges({
    super.key,
    required this.records,
    this.padding = EdgeInsets.zero,
  });

  final List<RecordType> records;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Wrap(
        spacing: 6,
        runSpacing: 5,
        children: [for (final record in records) RecordBadge(type: record)],
      ),
    );
  }
}

/// Zlata barva trofeje u serie s rekordem.
const Color kRecordGold = Color(0xFFFFC24B);

/// Oznameni primo v aplikaci, ze prave dokoncena serie zalomila rekord.
///
/// Vyjede shora, po par vterinach samo zmizi. Nahrazuje predchozi oznameni,
/// aby se pri rychlem odskrtavani serii nehromadila.
void showRecordBanner(
  BuildContext context, {
  required String exerciseName,
  required List<RecordType> records,
}) {
  if (records.isEmpty) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  _activeBanner?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _RecordBanner(
      exerciseName: exerciseName,
      records: records,
      onDismissed: () {
        if (entry.mounted) entry.remove();
        if (identical(_activeBanner, entry)) _activeBanner = null;
      },
    ),
  );
  _activeBanner = entry;
  overlay.insert(entry);
}

OverlayEntry? _activeBanner;

class _RecordBanner extends StatefulWidget {
  const _RecordBanner({
    required this.exerciseName,
    required this.records,
    required this.onDismissed,
  });

  final String exerciseName;
  final List<RecordType> records;
  final VoidCallback onDismissed;

  @override
  State<_RecordBanner> createState() => _RecordBannerState();
}

class _RecordBannerState extends State<_RecordBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(const Duration(milliseconds: 3200), _close);
  }

  Future<void> _close() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    return Positioned(
      top: MediaQuery.paddingOf(context).top + 8,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -1.5),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(
          opacity: curved,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: _close,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF241D0B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kRecordGold.withValues(alpha: 0.6)),
                  boxShadow: [
                    BoxShadow(
                      color: kRecordGold.withValues(alpha: 0.25),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: kRecordGold,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'New personal record!',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: kRecordGold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.exerciseName} · '
                            '${widget.records.map((r) => r.label).join(', ')}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
