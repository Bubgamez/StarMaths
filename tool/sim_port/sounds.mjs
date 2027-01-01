// node sounds.mjs <prototype/index.html> <prototype/audio> <apps/mobile/assets/sfx>
// Plays every sound effect and the music in Chromium, as the simulation makes them, and saves them as files for the app.
import fs from 'fs'; import { execFileSync } from 'child_process'; import { createRequire } from 'module';
const { chromium } = createRequire(import.meta.url)('playwright');
const [page, audio, out] = process.argv.slice(2), b = await chromium.launch(), p = await b.newPage();
// the radar on the planet walk has no name of its own in the simulation: five tones, higher when closer
const radar = `[0,1,2,3,4].forEach(k => { SFX['radar' + k] = g => { for (let i = 0; i < 2; i++) tone(g, { f: 420 + k * 160, t: i * .13, d: .16, v: .25, wet: .8 }); }; });\n  `;
const js = fs.readFileSync(`${audio}/audio.js`, 'utf8').replace('SFX.giggle = g', radar + 'SFX.giggle = g'); if (!js.includes('radar')) throw new Error('no place for the radar');
await p.route('**/*', r => { const q = new URL(r.request().url()).pathname; return r.fulfill(q === '/' ? { contentType: 'text/html', body: fs.readFileSync(page, 'utf8') } : q === '/audio/audio.js' ? { contentType: 'text/javascript', body: js } : q === '/audio/lines-sv.js' ? { contentType: 'text/javascript', body: fs.readFileSync(`${audio}/lines-sv.js`) } : { status: 404 }); });
await p.goto('http://sim.test/'); await p.waitForFunction(() => window.StarAudio);
const take = (name, secs) => p.evaluate(async ([n, s]) => { const [l, r] = await StarAudio.render(n, s), o = new Int16Array(l.length * 2); for (let i = 0; i < l.length; i++) { o[i * 2] = Math.max(-1, Math.min(1, l[i])) * 32767; o[i * 2 + 1] = Math.max(-1, Math.min(1, r[i])) * 32767; } let t = ''; const b = new Uint8Array(o.buffer); for (let i = 0; i < b.length; i += 32768) t += String.fromCharCode(...b.subarray(i, i + 32768)); return btoa(t); }, [name, secs]).then(t => Buffer.from(t, 'base64'));
const save = (name, pcm, q) => execFileSync('ffmpeg', ['-v', 'error', '-y', '-f', 's16le', '-ar', '44100', '-ac', '2', '-i', 'pipe:0', '-c:a', 'libvorbis', '-q:a', q, `${out}/${name}.ogg`], { input: pcm });
fs.mkdirSync(out, { recursive: true }); for (const f of fs.readdirSync(out)) if (f.endsWith('.ogg')) fs.unlinkSync(`${out}/${f}`);
const names = [...await p.evaluate(() => StarAudio.names)];
for (const n of names) { let d = await take(n, 6), e = d.length / 4; while (e > 4410 && Math.abs(d.readInt16LE(e * 4 - 4)) < 12 && Math.abs(d.readInt16LE(e * 4 - 2)) < 12) e -= 64; save(n, d.subarray(0, Math.floor(e) * 4), '3'); }
// 28 bars of 8 seconds, after which chords and bells start over; cut so that the end runs into the beginning
const bar = 44100 * 4 * 8, m = await take('music', 29 * 8); save('music', m.subarray(bar, bar * 29), '2');
await b.close(); console.log(names.length, 'effects and the music');
