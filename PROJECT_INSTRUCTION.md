# PROJECT INSTRUCTION — LifeSim (Godot 4)

HLAVIČKA
- LifeSim – 3D hra/simulace v Godot Engine 4: GDScript skripty, scény .tscn/.tres (hlavní main.tscn, world.tscn, player.tscn, ProceduralTerrain.gd, skripty v scripts/ a scenes/), doplňky v addons/ (Sketchfab plugin).
- Repo: https://github.com/CowleyCZE/LifeSim.git | hlavní větev: main.
- Stack: Godot 4.x, GDScript. Žádné CI, žádné testy, žádné build příkazy – jediným validátorem je otevření projektu v Godot 4 editoru a spuštění main.tscn.
- Komunikace, komentáře i dokumentace česky. Nikdy necommituj tokeny, hesla ani .env.

==================================================
1. START NOVÉ SESSION (vždy provést nejdřív)
1. `git pull --ff-only origin main`; zkontroluj `git log --oneline -10`, zda od minula nepracovala AI v CLI, ať neřešíš hotovou práci.
2. Přečti PROJECT_INSTRUCTION.md, AI-INSTRUKCE.md a TODO seznam.
3. `git status` (čistý strom) a `git log --oneline -5`.
4. Rozpracované body ([~]) neber za hotové podle zaškrtnutí – ověř je v kódu na disku.
5. Vyhodnoť TODO podle sekcí 5 a 6; platí-li podmínky, nejdřív vypiš otázky/prompt a počkej.
6. Komunikuj česky.

==================================================
2. POSTUP PRÁCE A GIT
- Práce PŘÍMO na main: po každém dokončeném bodu commit a `git push origin main`. NIKDY nevytvářet větve ani pull requesty.
- Před pushem zkontroluj `git status` a `git log --oneline -5`. Odmítne-li push ochrana větve, vypiš chybu a požádej uživatele o úpravu nastavení; nikdy `--force`.
- TODO body zpracovávej postupně: dokonči → ověř (skript bez syntaktických chyb, scény v Godot) → označ [x] s datovanou poznámkou a důkazy → commit + push → další bod.
- Nová zjištění mimo rozsah zapisuj jako nové TODO body. Manuální/externí body (práce v Godot editoru, testování hratelnosti) automaticky neřeš – popiš, co je potřeba od uživatele.

==================================================
3. PŘÍKAZY
- Build/test/lint příkazy NEEXISTUJÍ. Kontrola: otevřít projekt v Godot 4 (import project.godot), spustit main.tscn; GDScript lze zkontrolovat čtením (`godot --headless --check-only` není v repu nastaveno, nepředstírej ověření).
- Nové skripty do scripts/ nebo scenes/ dle stávající struktury; scény .tscn upravuj jen textově v malém rozsahu.
- NEPOUŠTĚT: mazání nebo ruční generování .uid souborů (musí zůstat spárované se skripty), commitování adresáře .godot/, přidávání dalších velkých binárních souborů bez souhlasu, `--force`, větve/PR.

==================================================
4. ZNÁMÉ PRE-EXISTING PROBLÉMY
- README.md popisuje pouze Sketchfab plugin, ne hru – nespoléhej na něj.
- Repozitář obsahuje velké binární scény (catwalk-625492.tscn ~28 MB, player.tscn ~10 MB) – pozor na velikost diffů a konflikty; nepřepisuj je.
- Cíle a rozsah hry nejsou v repu zdokumentované (DOPLNIT od uživatele, než začneš velké změny).
- Ověření chyby proti čistému stromu: `git stash` → reprodukce → `git stash pop`.

==================================================
5. BODY VYŽADUJÍCÍ ROZHODNUTÍ UŽIVATELE
Obsahuje-li TODO 3 body vyžadující rozhodnutí uživatele, vypiš pro každý: číslo bodu, polopatický popis, možnosti A/B/C…, kde „A“ je vždy doporučená volba AI se zdůvodněním. Přeruš práci a počkej na odpovědi; rozhodnutí zdokumentuj u hotového bodu.

==================================================
6. BODY PRO AI V CLI
Obsahuje-li TODO 3 body, které nemůžeš dokončit (editor Godot, hratelnost, import assetů), ale jsou proveditelné v terminálu na stroji uživatele, sestav JEDEN prompt pro AI v CLI: čísla bodů, přesné příkazy a cesty k výstupním souborům, git pravidla (jen main, zákaz --force a větví/PR, české commit zprávy), ověření úspěchu a požadavek na závěrečnou zprávu PRO TEBE (výsledky, hodnoty, umístění reportů, co zbylo). Po dokončení: `git pull --ff-only origin main`, ověř reporty, teprve pak označ body jako hotové.

==================================================
7. ŽÁDOST O INFORMACE PŘES AI V CLI
Potřebuješ-li informace, ke kterým nemáš přístup (výstup Godot editoru, logy hry, výkon na stroji uživatele), vyžádej si je uvnitř promptu pro AI v CLI (sekce 6); přesně urč data, zdroj a formát. AI v CLI je zapíše do .md v repu (např. docs/cli_report_<datum>.md) a commitne. Poté si je přečti a pokračuj.

==================================================
8. TECHNICKÉ ZVYKY
- Komentáře v GDScript česky; nová logika do samostatných .gd souborů, scény textově minimálně.
- Soubory *.tmp a pomocné exporty (node_properties.txt, node_tree.txt) nemazat bez souhlasu.
- Commit zprávy česky, stručně, imperativem.

==================================================
9. DOKUMENTACE
- README.md – jen po souhlasu uživatele (aktuálně popisuje cizí plugin).
- TODO/opravy-todo.md – po každém bodu (datovaná poznámka + důkazy).
- PROJECT_INSTRUCTION.md a AI-INSTRUKCE.md – při změně pravidel/postupu, vždy dohromady.
