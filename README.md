# Star Rescue (StarMaths)

A space maths adventure for children aged 6 to 18. The child flies a ship
between topic planets (Addition, Subtraction, ...), earns yellow stars for
cosmetics, uses one jump of daily fuel per new planet on the free tier, and
earns red stars on subscription planets.

Built with Flutter and Flame. See the architecture and sprint plan doc for the
full design.

## Layout

```
apps/mobile/            Flutter app (iOS, Android, web preview)
  lib/features/galaxy/  map, travel, fuel
  lib/features/planet/  Flame scene + session controller
  lib/features/hangar/  ship and astronaut cosmetics (planned)
  lib/features/quests/  daily quests, streaks (planned)
  lib/features/parent/  parent gate, dashboard, settings (planned)
  lib/data/             Drift tables, repositories, sync (planned)
packages/maths_core/    pure Dart: problems, seeded generators, adaptive rating
packages/economy/       pure Dart: stars, fuel, wallet ledger
backend/supabase/       SQL migrations, RLS, edge functions (planned)
content/                planets.yaml and later quests and story
.github/workflows/      CI: format, analyze, test, web build
```

The packages under `packages/` have no Flutter imports, so all game rules are
tested with plain `dart test`.

## Getting started

Needs Flutter 3.50 or newer (Dart 3.14). The repo is a Dart pub workspace, so
one `pub get` at the root resolves everything.

```sh
flutter pub get
flutter analyze
(cd packages/maths_core && dart test)
(cd packages/economy && dart test)
(cd apps/mobile && flutter test)
(cd apps/mobile && flutter run -d chrome)   # or an emulator / device
```

## What works today

- Galaxy screen with four free planets and one locked subscription planet.
- One new planet per day on free fuel; replaying the same planet is free.
- Addition planet: 10 problems over a Flame starfield, adapting across five
  levels with an Elo-style rating, 1 to 3 stars per answer and a perfect-run
  bonus.
- State is in memory only; Drift storage and sync arrive in sprints 3 to 6.

## Art

`apps/mobile/assets/art/` holds the Cinematic 2.5D art pack (v1.1) as WebP, with
`2.0x/` and `3.0x/` density variants. Use the paths in
`apps/mobile/lib/art/art.dart` (`Art.pltPlusPrimeGlobe`, `Art.uiStarGold`...)
instead of typing file names. Build the pilot from
`pilotLayers()` in `lib/art/pilot_layers.dart` (all layers share one canvas). After adding art, run
`python3 tool/gen_art.py assets/art lib/art/art.dart` from `apps/mobile`.
