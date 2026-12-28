import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'rank_assets.dart';
import 'rank_model.dart';

/// Emblém jednoho ranku.
///
/// Kreslí se z rastrového obrázku v `assets/ranks/` – [division] vybírá
/// variantu I–III (u Alphy se ignoruje, ta má jedinou podobu).
/// Když obrázek chybí, zobrazí se neutrální zástupný odznak.
class RankEmblem extends StatelessWidget {
  const RankEmblem({
    super.key,
    this.tier,
    this.size = 44,
    this.division = 3,
    this.active = false,
  });

  final RankTier? tier;
  final double size;

  /// 1–3. Divize v rámci tieru.
  final int division;

  /// Zvýrazněný rank (aktuální). Obrázky mají vlastní stín, takže se sem
  /// promítá jen do sémantiky a případného budoucího zvýraznění.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final value = tier;

    if (value == null) {
      return _placeholder();
    }

    final asset = rankEmblemAsset(value, division.clamp(1, 3));

    return Semantics(
      label: '${value.label} emblem',
      child: SizedBox(
        key: ValueKey('rank-emblem-${value.name}'),
        width: size,
        height: size,
        child: asset == null
            ? _placeholder()
            : Transform.scale(
                scale: _visualScale(value),
                child: Image.asset(
                  asset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => _placeholder(),
                ),
              ),
      ),
    );
  }

  /// Optické zvětšení emblému (bez změny layoutu). Vyšší ranky mají široká
  /// křídla a ve čtverci vychází štít menší, proto se víc zvětšují.
  static double _visualScale(RankTier tier) => switch (tier) {
    RankTier.alpha => 1.3,
    RankTier.master || RankTier.grandmaster => 1.25,
    _ => 1.12,
  };

  /// Prázdný odznak pro neznámý rank nebo chybějící obrázek.
  Widget _placeholder() {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.outline, width: 1.5),
        ),
        child: Center(
          child: Text(
            '—',
            style: TextStyle(
              fontSize: size * 0.32,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Velký kruhový odznak s ikonou ranku a římskou divizí.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, this.size = 64});

  final RankValue? rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = rank;

    return RankEmblem(
      tier: value?.tier,
      size: size,
      division: value?.division ?? 3,
      active: value != null,
    );
  }
}

/// Samostatný emblém tieru bez divize – pro přehled ranků a vysvětlivky.
class RankTierMark extends StatelessWidget {
  const RankTierMark({
    super.key,
    required this.tier,
    this.size = 44,
    this.division = 3,
    this.active = false,
  });

  final RankTier tier;
  final double size;
  final int division;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return RankEmblem(
      tier: tier,
      size: size,
      division: division,
      active: active,
    );
  }
}

/// Malý štítek s celým názvem ranku.
class RankPill extends StatelessWidget {
  const RankPill({super.key, required this.rank, this.dense = false});

  final RankValue? rank;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final value = rank;
    final color = value?.tier.color ?? AppTheme.textMuted;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: value == null ? 0.06 : 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) ...[
            Icon(value.tier.icon, size: dense ? 11 : 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            value?.label ?? '—',
            style: TextStyle(
              fontSize: dense ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tenká lišta postupu k dalšímu ranku.
class RankProgressBar extends StatelessWidget {
  const RankProgressBar({super.key, required this.rank, this.showLabel = true});

  final RankValue rank;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final next = rank.nextLabel;
    final percent = (rank.progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  next == null ? 'Max rank reached' : 'Next: $next',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                next == null ? '100 %' : '$percent %',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: rank.tier.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: rank.progress,
            minHeight: 6,
            backgroundColor: AppTheme.overlay.withValues(alpha: 0.06),
            color: rank.tier.color,
          ),
        ),
      ],
    );
  }
}

/// Ikona skupiny – drží se stejného vizuálního jazyka jako zbytek appky.
IconData rankGroupIcon(String group) => switch (group) {
  'Arms' => Icons.fitness_center_rounded,
  'Legs' => Icons.directions_run_rounded,
  'Back' => Icons.airline_seat_recline_normal_rounded,
  'Chest' => Icons.favorite_rounded,
  'Shoulders' => Icons.accessibility_new_rounded,
  'Abs' => Icons.self_improvement_rounded,
  _ => Icons.circle_outlined,
};

String formatRankKg(double kg) {
  if ((kg - kg.roundToDouble()).abs() < 0.05) return kg.round().toString();
  return kg.toStringAsFixed(1);
}

/// Výběr tabulky standardů – muži, nebo ženy.
///
/// Strength Level publikuje pro každý cvik obě tabulky; tenhle přepínač
/// rozhoduje, která se použije.
class RankSexSelector extends StatelessWidget {
  const RankSexSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final RankSex? value;
  final ValueChanged<RankSex> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _choice(RankSex.male, 'Men', Icons.male_rounded)),
        const SizedBox(width: 10),
        Expanded(child: _choice(RankSex.female, 'Women', Icons.female_rounded)),
      ],
    );
  }

  Widget _choice(RankSex sex, String label, IconData icon) {
    final selected = value == sex;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onChanged(sex),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.accent.withValues(alpha: 0.16)
                : AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppTheme.accent
                  : AppTheme.overlay.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppTheme.accentBright : AppTheme.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
