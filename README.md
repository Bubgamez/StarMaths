# Star Rescue (StarMaths)

A space maths adventure in Swedish for children aged 5 to 9. The child flies a
ship between 17 planets, solves tasks, chases Virrvarret and gives Luma her
lights back. Names are not final.

The app runs **the same script as the clickable simulation**, turned into Dart
by a tool, so that both always ask the same questions and tell the same story.
There is no web page inside the app: the screens are drawn with Flutter.

## Layout

```
apps/mobile/            The app (iOS first; also Android and a web preview)
  lib/src/game_view.dart     runs the game: frames, touch, saving, keyboard
  lib/src/fit.dart           keeps the page clear of the notch
  lib/src/sound.dart         Orbi's voice, effects and music
  lib/src/worksheet_pdf.dart the parents' worksheets as a PDF
  assets/               pictures, fonts, sounds and 15,581 recorded lines
packages/sim_core/      the simulation's script in Dart (*.g.dart, generated)
                        on a small JavaScript runtime (js.dart)
packages/sim_stage/     draws what the script writes: html, css, svg,
                        animation, touch and scrolling
packages/maths_core/    the first version's rules, no longer used by the app
packages/economy/       the same, for stars and fuel
tool/sim_port/          turns a new version of the simulation into the app
.github/workflows/      CI: format, analyze, tests, web and iPhone builds
```

## Bring over a new version of the simulation

Never edit the `*.g.dart` files. Change the simulation and run the tools again,
which needs Node, and ffmpeg and Chromium for the sounds. See
[tool/sim_port/README.md](tool/sim_port/README.md).

## Getting started

Needs Flutter 3.50 or newer (Dart 3.14). The repo is a Dart pub workspace, so
one `pub get` at the root resolves everything.

```sh
flutter pub get
flutter analyze
(cd packages/sim_core && dart test)        # 2,040 questions, same as the simulation
(cd packages/sim_stage && flutter test test/play_test.dart)
(cd apps/mobile && flutter test)           # SHOTS=<folder> saves pictures
(cd apps/mobile && flutter run)            # an iPhone, an emulator or Chrome
```

## Not the same as in the simulation

- Nothing about the play is sent anywhere. The save stays on the phone.
- Buying the parents' package is still pretended: no payment is connected.
- On phones with a notch the page is a little lower, and the fullest questions
  are drawn closer together.
