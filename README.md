# LifeSim

> **Stav: pozastavený prototyp** (označeno 26. 12. 2026 podle auditu
> repozitářů). Projekt se aktivně nevyvíjí a nearchivuje se bez rozhodnutí
> vlastníka; tento README nahrazuje dřívější README převzaté ze Sketchfab
> pluginu, které s projektem nesouviselo.

Raný 3D prototyp simulace života v **Godot 4.4** (GDScript, mobilní
renderer): procedurální terén, postava, vozidla, interaktivní objekty a
sbíratelné předměty. Vznikl v říjnu 2025 jako experiment s importovanými
3D assety (Sketchfab) a skládáním scény.

## Spuštění

1. Nainstaluj Godot **4.4** (jiná verze může projekt při otevření
   nevratně převést).
2. Otevři `project.godot` v editoru a nech proběhnout import assetů
   (velké textury a modely – první import chvíli trvá).
3. Spusť hlavní scénu (F6/F5 podle nastavení projektu).

Exportní presety (`export_presets.cfg`) v repozitáři zatím nejsou;
postup jejich vytvoření je v `AGENTS.md`.

## Struktura

- `main.tscn`, `world.tscn`, `player.tscn` – hlavní scény
- `ProceduralTerrain.gd`, `scripts/`, `scenes/` – herní skripty a scény
- `Assets/` – modely a textury (velké soubory, viz Git LFS níže)
- `addons/` – pluginy editoru (mimo jiné Sketchfab importér)
- `docs/HERNI-SMYCKA.md` – zamýšlená herní smyčka a nejbližší kroky,
  pokud se projekt někdy oživí

## Velké soubory / Git LFS

Repozitář obsahuje velké assety (textury přes 10 MB, scény
`catwalk-625492.tscn` ~28 MB a `player.tscn` ~10 MB s vloženými daty).
`.gitattributes` proto směruje modely a velké textury/scény do Git LFS.
Pozor: `.gitattributes` platí pro nové commity – existující historie se
bez migrace (`git lfs migrate import`, přepis historie) nezmenší a klon
dál stahuje vše. Migrace je samostatné rozhodnutí vlastníka, viz
`AGENTS.md`.
