# From the simulation to the app

`<proto>` is the simulation's folder, with `index.html`, `art/` and `audio/`.

| What changed | Run from the root of the repo |
| --- | --- |
| The game, its texts or its look | `npm i --no-save acorn`, then `node tool/sim_port/port.mjs <proto>/index.html` |
| What Orbi says, and when | `node tool/sim_port/audio.mjs <proto>/audio` |
| Recorded lines | `python3 tool/sim_port/voice.py <proto>/audio/clips apps/mobile/assets/voice` |
| Effects or music | `node tool/sim_port/sounds.mjs <proto>/index.html <proto>/audio apps/mobile/assets/sfx` |
| Pictures | copy `<proto>/art` to `apps/mobile/assets/art` |

`port.mjs` and `audio.mjs` stop with `NOT PORTED` when the script uses something
new from JavaScript or the browser: add it to `js2dart.mjs`, to
`packages/sim_core/lib/src/js.dart` or to `packages/sim_stage`.

## Check it

- `golden.mjs` asks the simulation 2,040 questions and writes them down for
  `packages/sim_core/test/golden_test.dart`.
- `compare.mjs <plan.json>` plays the same steps in both and saves the pictures
  side by side, with what Orbi said in each. A plan holds `sim`, `art`, `fonts`,
  `out`, `save`, `key`, `steps` and, for the sound, `voice` (`<proto>/audio`).
  The steps are `click`, `type`+`into`, `scroll`+`to`, `set`, `fn`, `act`,
  `answer`, `html`, `rect`, `wait` and `shot`.
- `packages/sim_stage/test/play_test.dart` presses buttons at random (`STEPS`,
  `SEEDS`) and fails when something is not supported.

Names that the app answers itself are in `names.mjs`.
