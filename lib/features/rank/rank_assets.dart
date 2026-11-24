import 'rank_model.dart';

/// Cesta k rastrovému emblému pro daný tier a divizi.
///
/// Emblémy jsou PNG s průhledným pozadím v `assets/ranks/`. Když by soubor
/// chyběl, `RankEmblem` se vrátí k vektorovému `CustomPainter`u.
String? rankEmblemAsset(RankTier tier, int division) {
  final d = division.clamp(1, 3);
  return switch (tier) {
    RankTier.iron => 'assets/ranks/iron_$d.png',
    RankTier.bronze => 'assets/ranks/bronze_$d.png',
    RankTier.silver => 'assets/ranks/silver_$d.png',
    RankTier.gold => 'assets/ranks/gold_$d.png',
    RankTier.platinum => 'assets/ranks/platinum_$d.png',
    RankTier.diamond => 'assets/ranks/diamond_$d.png',
    RankTier.master => 'assets/ranks/master_$d.png',
    RankTier.grandmaster => 'assets/ranks/grandmaster_$d.png',
    RankTier.alpha => 'assets/ranks/alpha.png',
  };
}
