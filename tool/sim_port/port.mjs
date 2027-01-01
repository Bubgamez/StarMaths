// node port.mjs <prototype/index.html> : writes packages/sim_core/lib/src/sim.g.dart
import fs from 'fs'; import crypto from 'crypto'; import { execFileSync } from 'child_process';
import { parseSim, port } from './js2dart.mjs'; import { ROOTS, HOOKS, SKIP } from './names.mjs';
const html = fs.readFileSync(process.argv[2], 'utf8'), r = port(parseSim(html), ROOTS, HOOKS, SKIP);
if (process.argv.includes('-v')) console.log(r.names.length, r.names.join(' '));
for (const [k, v] of r.unknown) console.log('NOT PORTED', k, '::', v.slice(0, 170));
if (r.unknown.size) process.exit(1);
const out = new URL('../../packages/sim_core/lib/src/sim.g.dart', import.meta.url).pathname;
fs.writeFileSync(out, `// GENERATED from the simulation by tool/sim_port. Do not edit: change the
// simulation and run the tool again. Source sha256: ${crypto.createHash('sha256').update(html).digest('hex').slice(0, 16)}
// ignore_for_file: type=lint
// dart format off
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_label, unused_element

import 'js.dart';

${r.code}

/// Fills in the tables that the simulation builds when it starts.
void simInit() {
${r.init}
}
`);
console.log('wrote', r.names.length, 'names');
