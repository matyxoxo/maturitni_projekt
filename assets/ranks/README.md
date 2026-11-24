# Rank emblémy (rastrové obrázky)

Sem nahraj obrázky ranků. Až tu budou, zaregistruji složku v `pubspec.yaml`
a napojím je do appky místo vektorových emblémů.

## Formát

- **PNG s průhledným pozadím** (alpha kanál).
- **Čtverec**, doporučeně **512 × 512 px** (stačí i 1024 × 1024).
- Emblém by měl být **vycentrovaný** a s rezervou kolem dokola
  (křídla potřebují místo do stran, nic nesmí být uříznuté).
- Všechny ranky by měly mít **stejné optické měřítko** (např. stejná výška štítu).

## Názvy souborů

Přesně takhle (malá písmena, podtržítko, číslo divize):

| Tier        | Divize I          | Divize II          | Divize III          |
| ----------- | ----------------- | ------------------ | ------------------- |
| Iron        | `iron_1.png`      | `iron_2.png`       | `iron_3.png`        |
| Bronze      | `bronze_1.png`    | `bronze_2.png`     | `bronze_3.png`      |
| Silver      | `silver_1.png`    | `silver_2.png`     | `silver_3.png`      |
| Gold        | `gold_1.png`      | `gold_2.png`       | `gold_3.png`        |
| Platinum    | `platinum_1.png`  | `platinum_2.png`   | `platinum_3.png`    |
| Diamond     | `diamond_1.png`   | `diamond_2.png`    | `diamond_3.png`     |
| Master      | `master_1.png`    | `master_2.png`     | `master_3.png`      |
| Grandmaster | `grandmaster_1.png` | `grandmaster_2.png` | `grandmaster_3.png` |

Alpha má jen jednu variantu:

- `alpha.png`

Celkem **25 obrázků**.

## Kde se emblémy v appce zobrazují

Kreslí se ve velikostech **30, 40, 52, 72 a 84 px**, takže z 512px předlohy
budou ostré i na 3× displeji.
