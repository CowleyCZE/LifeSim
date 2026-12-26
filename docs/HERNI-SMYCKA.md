# Herní smyčka a plán (LIF-03)

Rozhodnutí z auditu 26. 12. 2026: LifeSim zůstává **pozastavený
prototyp** – nearchivuje se a aktivně se nevyvíjí. Tenhle dokument jen
zapisuje zamýšlenou smyčku, aby případné oživení nezačínalo od nuly.

## Co v prototypu už je

- 3D scéna s procedurálním terénem, postavou, vozidly a interaktivními /
  sbíratelnými objekty (Godot 4.4, importované assety).

## Zamýšlená herní smyčka (návrh)

1. Hráč se probudí v domě, má denní potřeby (energie, hlad, peníze).
2. Přes den plní jednoduché úkoly ve světě (sběr, převoz autem, drobné
   práce) a vydělává.
3. Večer vylepšuje dům/vybavení, což odemyká efektivnější úkoly.
4. Další den s těžšími cíli; selhání potřeb = ztráta dne, ne konec hry.

## Nejbližší tři kroky při oživení

1. Jedna hratelná scéna bez importovaných mega-assetů: postava, dům,
   jeden úkol, HUD s potřebami.
2. Ukládání stavu (den, peníze, potřeby) do `user://`.
3. Exportní preset + ověření na cílovém zařízení (viz `AGENTS.md`).

Do té doby: žádný vývoj, jen hygiena repozitáře.
