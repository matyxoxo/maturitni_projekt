import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import 'rank_model.dart';
import 'rank_repository.dart';
import 'rank_widgets.dart';

/// Přehled všech ranků od Ironu po Alphu.
///
/// Každý tier ukazuje všechny své divize s vlastním emblémem, takže je vidět
/// Iron I, Iron II i Iron III vedle sebe. Aktuální rank je zvýrazněný.
class RankTiersScreen extends ConsumerWidget {
  const RankTiersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(rankReportProvider).asData?.value.global;

    return Scaffold(
      appBar: AppBar(title: const Text('Ranks')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
        children: [
          if (current != null) ...[
            _TiersHeader(current: current),
            const SizedBox(height: 14),
          ],
          for (final tier in RankTier.values) ...[
            _TierCard(tier: tier, current: current),
            if (tier != RankTier.values.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _TiersHeader extends StatelessWidget {
  const _TiersHeader({required this.current});

  final RankValue? current;

  @override
  Widget build(BuildContext context) {
    final rank = current;
    if (rank == null) return const SizedBox.shrink();
    final color = rank.tier.color;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: AppTheme.heroGradient,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          RankBadge(rank: rank, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              rank.label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({required this.tier, required this.current});

  final RankTier tier;
  final RankValue? current;

  @override
  Widget build(BuildContext context) {
    final isCurrent = current?.tier == tier;
    final color = tier.color;
    final currentDivision = current?.division;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: isCurrent ? color.withValues(alpha: 0.14) : AppTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isCurrent
              ? color.withValues(alpha: 0.55)
              : color.withValues(alpha: 0.18),
          width: isCurrent ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                tier.label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: color,
                ),
              ),
              if (isCurrent) ...[
                const SizedBox(width: 8),
                _CurrentBadge(color: color),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (tier.hasDivisions)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 1; i <= 3; i++) ...[
                  if (i > 1) const SizedBox(width: 4),
                  Expanded(
                    child: _RankVariant(
                      tier: tier,
                      division: i,
                      highlighted: isCurrent && currentDivision == i,
                      color: color,
                    ),
                  ),
                ],
              ],
            )
          else
            _RankVariant(
              tier: tier,
              division: 3,
              highlighted: isCurrent,
              color: color,
            ),
          if (isCurrent) ...[
            const SizedBox(height: 10),
            RankProgressBar(rank: current!),
          ],
        ],
      ),
    );
  }
}

/// Jeden konkrétní rank – emblém s divizí a jejím označením.
class _RankVariant extends StatelessWidget {
  const _RankVariant({
    required this.tier,
    required this.division,
    required this.highlighted,
    required this.color,
  });

  final RankTier tier;
  final int division;
  final bool highlighted;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RankTierMark(
          tier: tier,
          size: 72,
          division: division,
          active: highlighted,
        ),
        const SizedBox(height: 4),
        if (tier.hasDivisions)
          Text(
            const ['I', 'II', 'III'][division - 1],
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: highlighted ? color : AppTheme.textMuted,
            ),
          ),
      ],
    );
  }
}

class _CurrentBadge extends StatelessWidget {
  const _CurrentBadge({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        'YOU',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}
