import '../../core/errors.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import 'rank_body.dart';
import 'rank_engine.dart';
import 'rank_model.dart';
import 'rank_repository.dart';
import 'rank_widgets.dart';

/// Zalozka Rank – osobni rank strom z historie treninku.
class RankScreen extends ConsumerWidget {
  const RankScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(rankReportProvider);
    try {
      await ref.read(rankReportProvider.future);
    } catch (_) {
      // Chybu zobrazi sama obrazovka pres error stav.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(rankReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rank'),
        actions: [
          IconButton(
            tooltip: 'All ranks',
            onPressed: () => context.push('/rank/tiers'),
            icon: const Icon(Icons.emoji_events_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        edgeOffset: 8,
        child: report.when(
          loading: () =>
              const _CenteredScroll(child: CircularProgressIndicator()),
          error: (error, _) => _CenteredScroll(
            child: _ErrorState(
              message: friendlyError(error),
              onRetry: () => _refresh(ref),
            ),
          ),
          data: (data) => _RankBody(report: data),
        ),
      ),
    );
  }
}

class _RankBody extends StatelessWidget {
  const _RankBody({required this.report});

  final RankReport report;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        _OverallCard(report: report),
        const SizedBox(height: 18),
        RankBodyMap(report: report),
        const SizedBox(height: 26),
        _SectionHeader(
          title: 'Muscle groups',
          trailing: report.rankedExerciseCount == 0
              ? null
              : '${report.rankedExerciseCount} ranked',
        ),
        const SizedBox(height: 12),
        if (report.groups.isEmpty)
          const _EmptyGroupsCard()
        else
          for (final group in report.groups) ...[
            _GroupCard(group: group),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

// ============================================================
//  Celkovy rank
// ============================================================

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.report});

  final RankReport report;

  @override
  Widget build(BuildContext context) {
    final rank = report.global;
    final groupsWithRank = report.groups.where((g) => g.rank != null).length;

    final String subtitle;
    if (rank == null) {
      subtitle = report.globalUnlockRemaining == 1
          ? 'Rank 1 more exercise to unlock'
          : 'Rank ${report.globalUnlockRemaining} more exercises to unlock';
    } else if (rank.tier == RankTier.alpha) {
      subtitle = 'Top 1 % — the highest rank';
    } else {
      subtitle =
          'Average of $groupsWithRank muscle groups · ${report.rankedExerciseCount} exercises';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: AppTheme.heroGradient,
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RankBadge(rank: rank, size: 84),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'OVERALL RANK',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.3,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            report.sex.label.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rank?.label ?? 'Locked',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: rank?.tier.color,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (rank != null)
            RankProgressBar(rank: rank)
          else
            _UnlockBar(
              current: report.rankedExerciseCount,
              target: kRankGlobalUnlockCount,
            ),
        ],
      ),
    );
  }
}

class _UnlockBar extends StatelessWidget {
  const _UnlockBar({required this.current, required this.target});

  final int current;
  final int target;

  @override
  Widget build(BuildContext context) {
    final value = (current / target).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 14,
              color: AppTheme.textMuted,
            ),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'Overall rank',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted,
                ),
              ),
            ),
            Text(
              '$current / $target',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.accentBright,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            color: AppTheme.accent,
          ),
        ),
      ],
    );
  }
}

class _GroupCard extends StatefulWidget {
  const _GroupCard({required this.group});

  final RankGroup group;

  @override
  State<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<_GroupCard> {
  bool _expanded = false;

  RankGroup get group => widget.group;

  /// Skupina s jediným svalem (Chest, Shoulders, Abs) se nerozbaluje –
  /// klepnutí rovnou otevře detail svalu.
  bool get _single => group.muscles.length == 1;

  void _onTap() {
    if (_single) {
      final muscle = group.muscles.first;
      if (muscle.exercises.isEmpty) return;
      final location = Uri(
        path: '/rank/muscle',
        queryParameters: {'group': group.name, 'muscle': muscle.name},
      ).toString();
      context.push(location);
    } else {
      setState(() => _expanded = !_expanded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = group.rank?.tier.color ?? AppTheme.outline;
    final tappable = !_single || group.muscles.first.exercises.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: tappable ? _onTap : null,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Row(
                children: [
                  MuscleBodyBadge(group: group.name, color: color, size: 58),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          TextSpan(
                            children: [
                              if (group.rank != null)
                                TextSpan(
                                  text: group.rank!.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              if (group.rank != null)
                                TextSpan(
                                  text: '  ·  ${group.rankedExercises} ranked',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textMuted,
                                  ),
                                )
                              else if (group.isEmpty)
                                const TextSpan(
                                  text: 'No ranked sets yet',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textMuted,
                                  ),
                                )
                              else
                                const TextSpan(
                                  text: 'Rank locked',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  RankBadge(rank: group.rank, size: 52),
                  SizedBox(
                    width: 24,
                    child: tappable
                        ? AnimatedRotation(
                            turns: !_single && _expanded ? 0.25 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: AppTheme.textMuted,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
          if (!_single)
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? Column(
                      children: [
                        const SizedBox(height: 6),
                        for (var i = 0; i < group.muscles.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.05),
                              indent: 4,
                              endIndent: 4,
                            ),
                          _MuscleRow(group: group, muscle: group.muscles[i]),
                        ],
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _MuscleRow extends StatelessWidget {
  const _MuscleRow({required this.group, required this.muscle});

  final RankGroup group;
  final RankMuscle muscle;

  @override
  Widget build(BuildContext context) {
    final hasData = muscle.exercises.isNotEmpty;
    final color = muscle.rank?.tier.color ?? AppTheme.outline;

    void open() {
      final location = Uri(
        path: '/rank/muscle',
        queryParameters: {'group': group.name, 'muscle': muscle.name},
      ).toString();
      context.push(location);
    }

    return InkWell(
      onTap: hasData ? open : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        child: Row(
          children: [
            MuscleBodyBadge(
              group: group.name,
              muscle: muscle.name,
              color: hasData ? color : null,
              size: 44,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    muscle.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: hasData ? null : AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        if (muscle.rank != null)
                          TextSpan(
                            text: muscle.rank!.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        if (muscle.rank != null)
                          TextSpan(
                            text:
                                '  ·  ${muscle.exercises.length} ${muscle.exercises.length == 1 ? 'exercise' : 'exercises'}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textMuted,
                            ),
                          )
                        else
                          const TextSpan(
                            text: 'No ranked sets yet',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            RankBadge(rank: muscle.rank, size: 40),
            SizedBox(
              width: 18,
              child: hasData
                  ? const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppTheme.textMuted,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
//  Vedlejsi stavy
// ============================================================

class _EmptyGroupsCard extends StatelessWidget {
  const _EmptyGroupsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: const Text(
        'Log a ranked exercise and your muscle groups will fill in here.',
        style: TextStyle(fontSize: 13, height: 1.45, color: AppTheme.textMuted),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: AppTheme.textMuted,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 36,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 14),
          const Text(
            'Could not load your ranks',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _CenteredScroll extends StatelessWidget {
  const _CenteredScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}
