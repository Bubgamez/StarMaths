// node golden.mjs <index.html> <out.json> : plays the simulation's own script with known random numbers and
// writes what it asked, so that the Dart tests can check that the app asks exactly the same.
import fs from 'fs'; import vm from 'vm'; import crypto from 'crypto'; import { parseSim } from './js2dart.mjs';
const { src } = parseSim(fs.readFileSync(process.argv[2], 'utf8'));
const inner = src.slice(src.indexOf('{') + 1, src.lastIndexOf('}')), boot = inner.lastIndexOf('// ================= frame scaling & boot');
let seed = 1; const rnd = () => { seed = (seed + 0x6D2B79F5) | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
const any = () => new Proxy(function () {}, { get: (t, k) => k === Symbol.toPrimitive ? () => 0 : k === Symbol.iterator ? function* () {} : any(), apply: () => any(), construct: () => any(), set: () => true });
const M = {}; for (const k of Object.getOwnPropertyNames(Math)) M[k] = Math[k]; M.random = rnd;
const ctx = vm.createContext({ Math: M, document: any(), window: {}, localStorage: { getItem: () => null, setItem() {} }, matchMedia: () => ({ matches: false }), Image: function () {}, setTimeout() {}, clearTimeout() {}, setInterval() {}, clearInterval() {}, requestAnimationFrame() {}, cancelAnimationFrame() {}, performance: { now: () => 0 }, navigator: {}, DOMMatrix: function () { return any(); }, console });
const list = JSON.parse(fs.readFileSync(new URL('./cases.json', import.meta.url)));
ctx.out = []; ctx.list = list; ctx.reseed = n => { seed = n; }; ctx.hash = s => crypto.createHash('md5').update(s).digest('hex').slice(0, 10);
vm.runInContext(`{ ${inner.slice(0, boot)}
  render = go = sheet = close = handsUpdate = function () {};
  const pack = p => p && JSON.stringify({ eq: String(p.eq), q: p.q || '', ans: String(p.ans), o: (p.o || []).map(String), hint: p.hint || '', fig: p.fig || '', done: p.done || '', h: p.h || 0, L: p.L }, (k, v) => v === null ? undefined : v);
  for (const age of list.ages) { S = blank(); S.disc = []; S.setup = 1; setAge(age); for (const pid of list.planets) for (let L = 0; L < 5; L++) for (let i = 0; i < list.n; i++) {
    S.planet = pid; RECENT.length = 0; QOFF = 0; reseed(age.length ? 99991 + i : age * 1000 + L * 100 + i); T = { m: L };
    const a = pack(genProblem(pid, L, i % 3 === 2)), b = pack(makeHands(pid, L)) || '', c = pack(special('v')) || ''; out.push([age, pid, L, i, hash(a + b + c), i ? undefined : a]); } }
}`, ctx, { filename: 'sim.js' });
fs.writeFileSync(process.argv[3], JSON.stringify(ctx.out.map(x => x.filter(v => v !== undefined))).replace(/\],\[/g, '],\n[')); console.log(ctx.out.length, 'cases');
