# AGENTS.md – LifeSim

> Stav: **pozastavený prototyp** (audit 26. 12. 2026). Jen minimální
> hygiena; nové herní funkce bez pokynu uživatele nepřidávat a projekt
> nearchivovat.

## Verze a spuštění

- **Godot 4.4** (`project.godot`: `config/features` obsahuje "4.4",
  mobilní renderer). Jinou verzi nepoužívat – editor projekt při otevření
  převádí.
- Otevřít `project.godot`, počkat na import, spustit hlavní scénu.
- Struktura: scény v kořenu a `scenes/`, skripty v kořenu a `scripts/`,
  assety v `Assets/`, pluginy v `addons/`. Plán herní smyčky:
  `docs/HERNI-SMYCKA.md`.

## Export

`export_presets.cfg` v repozitáři chybí, takže export zatím není
reprodukovatelný. Postup při oživení projektu:

1. V Godot 4.4 stáhnout exportní šablony stejné verze
   (Editor → Manage Export Templates).
2. Project → Export → přidat preset (Android/Windows podle cíle),
   uložit – vznikne `export_presets.cfg`, ten commitnout.
3. Exportovat do `build/` (necommitovat) a ověřit spuštění výsledku.

## Git LFS (LIF-02)

- `.gitattributes` směruje do LFS: `*.glb/gltf/fbx/blend`, zvuky,
  `Assets/**/*.png|jpg` a dvě velké scény (`catwalk-625492.tscn`,
  `player.tscn`). Před commitem assetů musí být nainstalované
  `git lfs install`, jinak se do repozitáře dostanou velké bloby.
- **Migrace historie není hotová.** Existující velké soubory zůstávají
  v historii; zmenšení klonu vyžaduje `git lfs migrate import` a force
  push – přepis historie, rozhodnutí vlastníka (včetně kvóty GitHub LFS).
- `.import` soubory a malé ikony v kořenu do LFS nepatří.
- Dočasné soubory editoru (`*.tmp`, např. `player.tscn45166535.tmp`)
  necommitovat.
