import fs from 'fs'; import { parseSim, port } from './js2dart.mjs';
const sim = parseSim(fs.readFileSync(process.argv[2], 'utf8'));
const r = port(sim, process.argv[3].split(','), (process.argv[4] || '').split(',').filter(Boolean));
console.log(r.names.length, r.names.join(' ')); console.log('init', r.init.length, r.init.slice(0, 300)); for (const [k, v] of r.unknown) console.log('UNKNOWN', k, '::', v.slice(0, 200));
