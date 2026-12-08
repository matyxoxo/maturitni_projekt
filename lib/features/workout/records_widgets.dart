import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'records_repository.dart';

/// Mini medaile s popiskem druhu rekordu (Weight / Volume / 1RM).
///
/// Jedna serie muze mit az tri tyto odznaky pod sebou.
class RecordBadge extends StatelessWidget {
  const RecordBadge({super.key, required this.type});

  final RecordType type;

  Color get _color => switch (type) {
    RecordType.weight => const Color(0xFFFFC24B),
    RecordType.volume => AppTheme.cyan,
    RecordType.oneRm => const Color(0xFFC08CFF),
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
