// node audio.mjs <prototype/audio> : turns what Orbi says, and when, into Dart
// (packages/sim_core/lib/src/voice.g.dart). The sounds themselves are played by
// the app: everything that made them in the browser is replaced by StarApp, see
// apps/mobile/lib/src/sound.dart.
import fs from 'fs'; import * as acorn from 'acorn'; import { port, STUBS } from './js2dart.mjs';
const dir = process.argv[2].replace(/\/$/, ''), out = new URL('../../packages/sim_core/lib/src/', import.meta.url).pathname;
// the script inside (() => { ... })()
const inside = f => { const s = fs.readFileSync(`${dir}/${f}`, 'utf8'); return s.slice(s.indexOf('(() => {') + 8, s.lastIndexOf('})();')); };
const write = (file, src, hooks, head, tail) => {
  const body = acorn.parse(src, { ecmaVersion: 2023, sourceType: 'script' }).body, r = port({ src, body }, '*', hooks);
  for (const [k, v] of r.unknown) console.log('NOT PORTED', file, k, '::', v.slice(0, 200));
  if (r.unknown.size) process.exitCode = 1;
  fs.writeFileSync(out + file, `// GENERATED from the simulation's audio/ by tool/sim_port/audio.mjs. Do not edit.\n// ignore_for_file: type=lint\n// dart format off\n// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_label, unused_element\n\n${head}\n${r.code}\n\n${tail(r.init)}\n`);
  console.log('wrote', file, r.names.length, 'names');
};
const must = (s, re, to) => { if (!re.test(s)) throw new Error('not found any more: ' + re); return s.replace(re, to); };

// how texts are spoken
let lines = inside('lines-sv.js');
lines = must(lines, /window\.StarLinesSV = (\{[^\n]*\});/, 'const StarLinesSV = $1;');
write('lines.g.dart', lines, [], "import 'js.dart';\n", i => `void linesInit() {\n${i}\n}`);

// when something is said and what makes a sound
let a = inside('audio.js');
const names = [...a.matchAll(/^ {4}(\w+): g =>/gm)].map(m => m[1]).concat([...a.matchAll(/^ {2}SFX\.(\w+) = g/gm)].map(m => m[1]), [72, 74, 76, 77, 79, 81].map(n => 'n' + n));
const cut = (from, to, put) => { const i = a.indexOf(from), j = a.indexOf(to, i); if (i < 0 || j < 0) throw new Error('not found any more: ' + from + ' ... ' + to); a = a.slice(0, i) + put + a.slice(j); };
a = must(a, /, L = window\.StarLinesSV,/, ',');
a = must(a, /\n  const base = [^\n]*/, '');
a = must(a, /const age = \(\) => [^\n]*/, 'const age = () => { const s = StarApp.save(); return s && s.setup ? s.age || null : null; };');
a = must(a, /const own = \(\) => [^\n]*/, 'const own = () => ((StarApp.save() || {}).myplanet || {}).name;');
cut('  let C = null, OUT', '  // menus are a little quieter', `
  let started = false; const SFX = { ${names.map(n => n + ': 1').join(', ')} }, lastAt = {};
  function sfx(name) { if (O.mute || !O.sfx || !started || !SFX[name]) return; const now = performance.now(); if (lastAt[name] > now - 60) return; lastAt[name] = now; StarApp.effect(name); }
`);
cut('  function musicTick()', '  // ================= voice', `
  function musicTick() {
    if (!started) return;
    const all = loud(); if (all !== master) { master = all; StarApp.loud(all); }
    const want = O.mute || !O.music || document.hidden ? 0 : talking() ? .16 : document.querySelector('#view .fb, #view .eq, #sheet.on .ans') ? .35 : .8;
    if (want !== level) { level = want; StarApp.music(want); }
  }
  function start() { if (started) return; started = true; master = loud(); StarApp.loud(master); setInterval(musicTick, 250); }
`);
cut('  const SY = window.speechSynthesis', '  const talking = ()', `
  let job = 0, current = null, idle = true; const CLIPS = { yes: 1 };
  const clip = t => StarApp.clip(t), sound = c => StarApp.ready(c), voices = () => StarApp.voices(), voice = () => StarApp.voice(O.voice);
`);
a = must(a, /const talking = \(\) => !idle,[^\n]*/, 'const talking = () => !idle;');
cut('  // true when the clip was played', '  // the speaker with a cross', `
  // true when the clip was played or stopped, false when it could not be loaded
  async function playClip(c, me) { const p = StarApp.play(c, () => me === job); current = 1; return p; }
  function speak(text) { current = 1; return StarApp.speak(text, O.voice); }
`);
a = must(a, /if \(started\) \{ const g = C\.out\.gain[^\n]*?musicTick\(\); \}/, 'if (started) musicTick();');
a = must(a, /if \(current && current\.stop\) current\.stop\(\); current = null; if \(SY\) SY\.cancel\(\);/, 'if (current) StarApp.stop(); current = null;');
a = must(a, /if \(O\.sfx && !O\.mute && started\) for \(let i = 0[^\n]*?\}\); if \(auto/, "if (O.sfx && !O.mute && started) StarApp.effect('radar' + k); if (auto");
a = must(a, /document\.head\.appendChild\(css\);/, '');
const css = /css\.textContent = `([\s\S]*?)`;/.exec(a)[1]; a = must(a, /const css = document[^\n]*\n\s*css\.textContent = `[\s\S]*?`;/, '');
a = must(a, / {2}if \(SY\) SY\.onvoiceschanged[^\n]*/, ''); a = a.replace(/\.onended/g, '.onended');
cut('  // browsers only allow sound after a tap', "  muteBtn($('phone'))", ''); cut('  // sound files for the real app', '  const API = ', '');
a = must(a, /const API = window\.StarAudio = \{[^\n]*\};/, 'const API = { say, hush, sfx, readAll, options: O, device: [], log: [], mute, loud };');
a = must(a, / {2}splash\(\);/, '');
// the texts in the settings that are about a browser
a = a.replace('Den här enheten har ingen svensk röst. Prova Chrome, Edge eller Safari, eller lägg till svenska i enhetens talinställningar.', 'Den här enheten har ingen svensk röst. Lägg till svenska i enhetens talinställningar.');
STUBS.L = 'StarLinesSV'; STUBS.StarApp = "jsHost('StarApp')";
write('voice.g.dart', a, [], "import 'js.dart';\nimport 'lines.g.dart';\n", i => `/// The look of the speaker buttons.\nconst voiceCss = r'''\n${css}''';\n\n/// Starts to listen to the page. Call it when the page is there.\nvoid voiceInit() {\nstarted = false;\n${i}\nstart([]);\nlook([]);\n}`);
