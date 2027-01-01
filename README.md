# AlphaLift

AlphaLift je pokročilá fitness aplikace pro iOS a Android, která kombinuje efektivní zaznamenávání tréninků s podrobným svalově-orientovaným systémem ranků.

Aplikace poskytuje strukturované sledování tréninkového pokroku, výpočet relativní síly vzhledem k tělesné hmotnosti a sdílení výkonů s přáteli.

---

## Použité technologie

* **Frontend:** Flutter (Dart)
* **Navigace:** go_router
* **State Management:** Riverpod
* **Backend & Databáze:** Supabase (PostgreSQL, Auth, Storage)
* **Lokální úložiště:** shared_preferences – záloha rozpracovaného tréninku v telefonu, takže přežije zavření nebo ukončení aplikace systémem
* **Fotky:** image_picker (foťák / galerie), vlastní ořez do kruhu, nahrávání do Supabase Storage
* **Cílové platformy:** Android a iOS (reset hesla přes odkaz v e-mailu je nastavený jen pro mobil)

---

## Spuštění

1. V kořeni projektu vytvoř soubor `.env` s klíči k Supabase:
   ```
   SUPABASE_URL=...
   SUPABASE_ANON_KEY=...
   ```
2. V Supabase (SQL Editor) postupně spusť soubory ze `supabase/migrations/` `0001` až `0008`, potom `supabase/seed.sql` a nakonec migrace `0009` a `0010` (mažou nepoužitelné cviky ze seedu, proto musí běžet až po něm).
3. V Supabase v *Authentication → URL Configuration → Redirect URLs* přidej `alphalift://reset` (reset hesla).
4. Připoj telefon s povoleným laděním přes USB a spusť `flutter run`.

---

## Klíčové funkce

### 1. Zaznamenávání tréninků
* **Různé typy sérií:** Podpora pro běžné série (`normal`), rozcvičovací série (`warmup`), drop-série (`drop_set`) a série do selhání (`failure`). Rozzcvičovací série se nezapočítávají do celkového objemu (volume).
* **Dynamické typy cviků (`exercise_type`):**
  * `weight_reps`: Váha a počet opakování (např. benčpres, dřep).
  * `bodyweight_reps`: Cviky s vlastní vahou (např. kliky).
  * `weighted_bodyweight`: Cviky s vlastní vahou a přidanou zátěží (např. vážené shyby).
  * `assisted_bodyweight`: Asistované cviky (např. asistovaný přítah na stroji).
  * `duration`: Statické výdrže měřené na čas (např. plank).
  * `distance_duration`: Kardio cviky měřené na vzdálenost a čas (např. běh).
* **Vlastní cviky:** Možnost vytvářet uživatelské cviky (`is_custom`) a přiřazovat je k příslušné svalové podskupině. Globální katalog má `user_id = NULL`.
* **Záloha rozpracovaného tréninku:** Rozpracovaný trénink se průběžně ukládá do telefonu. Po zavření nebo ukončení aplikace se po spuštění objeví jako minimalizovaný pasek, odkud se pokračuje, a doba tréninku se počítá od původního začátku.
* **Šablony (Routines):** Předpřipravené tréninkové plány s cílovými váhami a opakováními, lze je jedním tlačítkem spustit jako proběhlý trénink.
* **Dokončení tréninku:** Po stisku *Finish* se zobrazí souhrn, kde lze ještě upravit název, dobu trvání v minutách a datum a čas začátku.
* **Úprava uloženého tréninku:** Z historie nebo feedu lze otevřít *Edit* a upravit název, trvání, datum i všechny série (váhy, opakování, typy cviků).

### 2. Rank systém
* **Hierarchické hodnocení síly:** Aplikace počítá dosažený rank na třech úrovních:
  * **Hlavní svalová skupina:** Např. Ruce (*Gold III*)
  * **Podskupina svalů:** Např. Biceps (*Platinum II*)
  * **Konkrétní cvik:** Např. Preacher Curl (*Platinum III*)
* **Trvalý rank:** Rank cviku se bere z nejlepšího odhadovaného jednoho opakování (1RM, upravený Epleyho vzorec `váha × (1 + (opakování − 1) / 30)`), jaké uživatel kdy udělal. Porovnává se přímo s tabulkami standardů (Strength Level) zvlášť pro muže a ženy. Váha těla ani výška na rank nemají žádný vliv – aplikace je ani nevyžaduje. Rozhoduje jen nejlepší výkon a zvolená tabulka (muži / ženy).
* **Stupně:** Iron, Bronze, Silver, Gold, Platinum, Diamond, Master, Grandmaster a Alpha, každý s podstupni.
* **Varianty cviků:** Cviky bez vlastní tabulky (Smith machine, EZ tyč, jednoruční cviky na kladce) se hodnotí podle tabulky hlavního cviku vynásobené koeficientem.
* **Celkový rank:** Odemkne se od 10 ohodnocených cviků.

### 3. Sociální funkce
* **Tréninkový feed:** Zobrazování dokončených tréninků přátel.
* **Interakce:** Možnost udílení lajků (maximálně jeden na uživatele a trénink) a přidávání komentářů k tréninkům.
* **Sledování:** Systém vzájemného sledování uživatelů (`follow` / `following`).

### 4. Účet a profil
* Registrace a přihlášení e-mailem a heslem nebo přes Google (Supabase Auth).
* **Reset hesla:** e-mail s odkazem otevře aplikaci (`alphalift://reset`), kde uživatel nastaví nové heslo a poté se přihlásí. Adresu je potřeba přidat do *Redirect URLs* v Supabase (Authentication → URL Configuration).
* Onboarding: při prvním přihlášení si uživatel zvolí unikátní přezdívku (`username`) a tabulku standardů (muži / ženy). Váhu ani výšku aplikace nevyžaduje.
* **Profilová fotka:** pořízení foťákem nebo výběr z galerie, posun a přiblížení v kruhovém výřezu, uložení do Supabase Storage (bucket `avatars`).
* **Smazání účtu:** v Nastavení; trvale smaže účet i všechna data (databázová funkce `delete_my_account`).

---

## Databázová architektura

Projekt využívá relační databázové schéma s přísně čitelnou hierarchií pro rychlé dotazování na svalové skupiny a výpočty ranků. Primární klíče jsou typu `uuid`; profil v tabulce `users` se napojuje na interní účet ze Supabase Auth (`auth.users`).

### Hierarchie svalů a cviků

`Muscle Group` → `Sub-muscle Group` → `Exercise`

Tato hierarchie umožňuje efektivní vyhledávání cviků podle názvu i podle svalové partie (např. vyhledání hesla **"biceps"** vrátí jak cviky obsahující toto slovo v názvu, tak cviky spojené se svalovou podskupinou Biceps).

### ER Diagram Databáze

<img width="1551" height="992" alt="database-schema" src="https://github.com/user-attachments/assets/caca987f-2a8c-4a14-b0a5-580b402b6476" />

*Odkaz na schéma:* [Zobrazit diagram na dbdiagram.io](https://dbdiagram.io/d/6aca23c250a8c6fc361b8a12)

---

## Přehled databázových tabulek

1. **Uživatelé a sociální síť**
   * `users`: Profilové údaje (unikátní přezdívka, celé jméno, fotka) a pohlaví pro výběr tabulky standardů. Primární klíč `id` přebírá od Supabase Auth. Sloupec `body_weight_kg` v databázi zůstal z dřívější verze, aplikace ho už nepoužívá.
   * `follows`: Vztahy mezi uživateli (kdo koho sleduje). Složený primární klíč zamezuje duplicitním sledováním a sledování sama sebe.

2. **Svalová struktura a cviky**
   * `muscle_groups`: Nadřazené svalové partie (např. Chest, Back, Legs).
   * `sub_muscle_groups`: Konkrétní svaly spadající pod hlavní partie (např. Biceps, Triceps).
   * `exercises`: Globální i uživatelsky vytvořené cviky (`is_custom`) s odkazem na `sub_muscle_id` a definovaným `exercise_type`.

3. **Šablony tréninků (Routines)**
   * `routines`: Uživatelské tréninkové plány.
   * `routine_exercises`: Cviky zařazené do dané šablony (s pořadím a cílovým časem odpočinku mezi sériemi – `rest_time_seconds`).
   * `routine_sets`: Cílové hodnoty sérií v šabloně – váha, opakování, typ série (`set_type`) a případně čas (`duration_seconds`) či vzdálenost (`distance_meters`) pro intervalové/kardio cviky.

4. **Historie a záznam tréninků (Workouts)**
   * `workouts`: Záznam o proběhlém tréninku (název, trvání, případný odkaz na šablonu, ze které vznikl). Celkový objem se nepředpočítává v DB, ale počítá se z jednotlivých sérií.
   * `workout_exercises`: Cviky odcvičené v konkrétním tréninku.
   * `workout_sets`: Detailní data jednotlivých sérií (váha, opakování, trvání, vzdálenost, typ série, stav splnění).

5. **Sociální interakce**
   * `workout_likes`: Hodnocení tréninků jednotlivými uživateli (unikátní dvojice uživatel + trénink).
   * `workout_comments`: Komentáře k tréninkům.

6. **Rank**
   * `user_ranks`: Dosáhnutý rank uživatele na úrovni cviku, svalové podskupiny nebo hlavní svalové skupiny. Místo polymorfního `entity_id` používá tři samostatné cizí klíče (`exercise_id`, `sub_muscle_id`, `muscle_group_id`), z nichž je vždy přesně jeden vyplněný – díky tomu databáze hlídá integritu dat. Skóre a úroveň ranku se nepředpočítávají v DB, ale odvozují se při výpočtu ranků.
