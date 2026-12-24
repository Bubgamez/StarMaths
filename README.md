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
  lib/features/onboarding/  story intro and "Så spelar du"
  lib/features/galaxy/  map, travel, fuel
  lib/features/planet/  landing, level choice, missions
  lib/features/surface/ walk on the planet (Flame), robot hunt, guard
  lib/features/minigames/  Meteorregn, Minnesjakten, Tornbygget
  lib/state/            Riverpod state: progress, wallet, fuel
  lib/features/hangar/  ship and astronaut cosmetics (planned)
  lib/features/quests/  daily quests, streaks (planned)
  lib/features/parent/  parent gate, dashboard, settings (planned)
  lib/data/             Drift tables, repositories, sync (planned)
packages/maths_core/    pure Dart: generators for + − × ÷, adaptive dial, skill steps, levels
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

The app follows the clickable simulation, in Swedish. Names are not final.

- First launch: the season 1 story, then "Så spelar du" (also behind the ?
  button on the galaxy).
- Galaxy with Plusplaneten, Minusmånen, Gångertitanen, Divida and the locked
  Bråknebulosan. One new planet a day on free fuel; replays are free.
- First landing asks Lätt, Medel or Svår (1, 2 or 3 stars per right first
  answer, 0 if the first answer was wrong). Changeable on the planet.
- Missions of 10 multiple-choice problems over a Flame starfield, with Orbi's
  hint. Each topic has 5 skill steps; the next starts at 80% right. The
  adaptive dial moves slowly (last 10 answers, 8 answers between changes), but
  every 5 right first tries in a row make the maths harder at once. After 3
  wrong in a row the mission drops a step until 2 are right.
- "Utforska planeten": walk by tapping, dragging or arrow keys, follow the radar
  (Iskallt to Jättevarmt!) and "Leta här" to find the planet's sleeping robot
  (Pling, Mutter, Kuggis, Halvdan). One right answer wakes it and it follows
  you. The guard tells facts about the topic.
- Three mini-games per planet: Meteorregn, Minnesjakten and Tornbygget.
- State is in memory only; Drift storage and sync arrive in sprints 3 to 6.

Placeholders: the surface is drawn in code and the robots are a tinted Orbi
until the walk art from the art brief arrives.

## Art

`apps/mobile/assets/art/` holds the Cinematic 2.5D art pack (v1.1) as WebP, with
`2.0x/` and `3.0x/` density variants. Use the paths in
`apps/mobile/lib/art/art.dart` (`Art.pltPlusPrimeGlobe`, `Art.uiStarGold`...)
instead of typing file names. Build the pilot from
`pilotLayers()` in `lib/art/pilot_layers.dart` (all layers share one canvas). After adding art, run
`python3 tool/gen_art.py assets/art lib/art/art.dart` from `apps/mobile`.
