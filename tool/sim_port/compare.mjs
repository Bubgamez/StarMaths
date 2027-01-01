// node compare.mjs <plan.json> : plays the same steps in the app and in the simulation (in Chromium)
// and saves the pictures side by side in the plan's "out" folder.
import fs from 'fs'; import { execFile } from 'child_process'; import path from 'path'; import { createRequire } from 'module';
const { chromium } = createRequire(import.meta.url)('playwright');
const file = path.resolve(process.argv[2]), plan = JSON.parse(fs.readFileSync(file)), root = new URL('../../', import.meta.url).pathname; fs.mkdirSync(plan.out, { recursive: true });
const app = new Promise(done => execFile('flutter', ['test', 'test/shots.dart'], { cwd: root + 'packages/sim_stage', env: { ...process.env, PLAN: file }, maxBuffer: 1 << 26 }, (e, o, x) => done(e ? o.slice(-3000) + x.slice(-800) : '')));
const face = f => { const [, fam, w] = /^(Baloo2|Nunito|Symbols)_(\d+)/.exec(f); return `@font-face{font-family:"${fam === 'Baloo2' ? 'Baloo 2' : fam}";font-weight:${w};src:url(http://sim.test/fonts/${f})}`; };
const browser = async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 390, height: 844 } }), log = []; p.on('pageerror', e => log.push('browser: ' + e.stack.slice(0, 300)));
  await p.route('**/*', r => { const u = new URL(r.request().url()); if (u.host !== 'sim.test') return r.abort(); const q = decodeURIComponent(u.pathname);
    const f = q === '/' ? plan.sim : q.startsWith('/art/') ? plan.art + q.slice(4) : q.startsWith('/audio/') && plan.voice ? plan.voice + q.slice(6) : q.startsWith('/fonts/') ? plan.fonts + q.slice(6) : ''; if (!f || !fs.existsSync(f)) return r.fulfill({ status: 404 });
    if (q === '/') return r.fulfill({ contentType: 'text/html', body: fs.readFileSync(f, 'utf8').replace("\nSD('init'", "\nwindow.__sim = s => eval(s);\nSD('init'").replace('<style>', `<style>${fs.readdirSync(plan.fonts).map(face).join('')}</style><style>`) }); return r.fulfill({ body: fs.readFileSync(f) }); });
  await p.addInitScript(([k, s]) => { let seed = 7; window.__reseed = () => { seed = 7; }; Math.random = () => { seed = (seed + 0x6D2B79F5) | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; if (s) localStorage.setItem(k, s); }, [plan.key, plan.save ? JSON.stringify(plan.save) : '']);
  await p.goto('http://sim.test/#nosplash');
  for (const s of plan.steps) {
    try {
      if (s.answer) { await p.evaluate(a => { const T = __sim('T'); [...document.querySelectorAll('.ans[data-ans]')].find(e => (e.dataset.ans === String(T.p.ans)) === (a === 'right')).id = 'theAnswer'; }, s.answer); s.click = '#theAnswer'; }
      if (s.click) await p.evaluate(q => { const e = document.querySelector(q), r = e.getBoundingClientRect(), o = { bubbles: true, clientX: r.left + r.width / 2, clientY: r.top + r.height / 2, pointerId: 1 }; const t = document.elementFromPoint(o.clientX, o.clientY) || e; t.dispatchEvent(new PointerEvent('pointerdown', o)); t.dispatchEvent(new PointerEvent('pointerup', o)); t.dispatchEvent(new MouseEvent('click', { ...o, detail: 1, cancelable: true })); }, s.click);
      if (s.type) await p.evaluate(([q, v]) => { const e = document.querySelector(q); e.value = v; e.dispatchEvent(new Event('input', { bubbles: true })); }, [s.into, s.type]);
      if (s.set) await p.evaluate(m => { for (const [k, v] of Object.entries(m)) { const l = k.split('.'), z = l.pop(); let o = __sim('S'); for (const n of l) o = o[n]; o[z] = v; } }, s.set);
      if (s.html) await p.evaluate(h => { document.getElementById('view').innerHTML = h; }, s.html);
      if (s.act) await p.evaluate(a => { __reseed(); const b = document.createElement('button'); for (const k in a) b.setAttribute(k, a[k]); document.getElementById('view').appendChild(b); b.click(); b.remove(); }, s.act);
      if (s.fn) await p.evaluate(([f, ...a]) => { __reseed(); __sim(f)(...a); }, s.fn);
      if (s.rect) log.push(...await p.evaluate(([q, n]) => [...document.querySelectorAll(q)].slice(0, n).map(e => { const r = e.getBoundingClientRect(); return `sim rect ${q} ${e.tagName}.${e.className} ${[r.left, r.top, r.width, r.height].map(v => v.toFixed(1)).join(' ')} scroll ${e.scrollWidth}/${e.clientWidth} ${e.scrollHeight}/${e.clientHeight}`; }), [s.rect, s.n ?? 6]));
      if (s.scroll) await p.evaluate(([q, v]) => { document.querySelector(q).scrollTop = v; }, [s.scroll, s.to]);
    } catch (e) { log.push('browser step ' + JSON.stringify(s) + ' ' + e.message.split('\n')[0]); }
    await p.waitForTimeout(s.wait ?? 300); if (s.shot) await p.screenshot({ path: `${plan.out}/${s.shot}.sim.png` });
  }
  if (plan.voice) log.push(...await p.evaluate(() => StarAudio.log.map(l => 'sim says ' + l)));
  fs.writeFileSync(plan.out + '/save.json', await p.evaluate(k => localStorage.getItem(k) || 'null', plan.key)); const names = plan.steps.filter(s => s.shot).map(s => s.shot); return { b, p, log, names };
};
const [{ b, p, log, names }, err] = await Promise.all([browser(), app]); if (err) console.log(err);
for (let i = 0; i < names.length; i += 3) { // three pairs on each sheet, the simulation to the left
  const l = names.slice(i, i + 3), d = f => fs.existsSync(f) ? 'data:image/png;base64,' + fs.readFileSync(f).toString('base64') : '';
  await p.setViewportSize({ width: l.length * 800, height: 844 }); await p.setContent(`<body style="margin:0;display:flex;background:#f0f">${l.map(n => `<img src="${d(`${plan.out}/${n}.sim.png`)}" width=390 height=844><img src="${d(`${plan.out}/${n}.app.png`)}" width=390 height=844 style="margin:0 15px 0 5px">`).join('')}`); await p.screenshot({ path: `${plan.out}/sheet${i / 3}.png` });
}
await b.close(); console.log([...log, fs.existsSync(plan.out + '/log.txt') ? fs.readFileSync(plan.out + '/log.txt', 'utf8') : ''].join('\n'));
