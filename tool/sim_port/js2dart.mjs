// Turns the rules, tasks and texts of the simulation (one big script in
// prototype/index.html) into Dart, so that the app and the simulation always
// ask the same questions. See README.md in this folder.
import * as acorn from 'acorn';

const RESERVED = new Set(`assert break case catch class const continue default do else enum extends false final finally for if in is new null rethrow return super switch this throw true try var void while with
  dynamic List Map Set RegExp Fn String num int double bool Function Object late required await yield async jsHook get set`.split(/\s+/));
const MATH = new Set(['imul', 'tan', 'exp', 'log', 'log2', 'asin', 'acos', 'atan', 'cbrt', 'random', 'floor', 'ceil', 'round', 'abs', 'min', 'max', 'hypot', 'sin', 'cos', 'atan2', 'sqrt', 'PI', 'sign', 'trunc', 'pow']);
const BIN = { '+': 'jsAdd', '-': 'jsSub', '*': 'jsMul', '/': 'jsDiv', '%': 'jsMod', '**': 'jsPow', '<': 'jsLt', '>': 'jsGt', '<=': 'jsLe', '>=': 'jsGe', '===': 'jsEq', '==': 'jsLoose', in: 'jsIn', '|': 'jsBitOr', '&': 'jsBitAnd', '^': 'jsBitXor', '<<': 'jsShl', '>>': 'jsShr', '>>>': 'jsUshr' };
// things about the browser that are always the same in the app
export const STUBS = { RM: 'false' };
// the browser objects that the app has its own versions of (packages/sim_stage)
const HOST = new Set(['document', 'window', 'localStorage', 'navigator', 'performance', 'innerWidth', 'innerHeight', 'getComputedStyle', 'requestAnimationFrame', 'cancelAnimationFrame', 'setTimeout', 'clearTimeout', 'setInterval', 'clearInterval', 'matchMedia', 'addEventListener', 'console', 'speechSynthesis', 'fetch', 'alert', 'confirm', 'encodeURIComponent', 'decodeURIComponent', 'btoa', 'atob', 'queueMicrotask', 'location', 'CSS', 'crypto', 'OBAudio']);
const HOSTNEW = new Set(['Image', 'MutationObserver', 'DOMMatrix', 'Audio', 'Blob', 'Uint8Array', 'ResizeObserver', 'AudioContext', 'SpeechSynthesisUtterance', 'TextEncoder', 'Intl', 'FileReader', 'PointerEvent', 'Event', 'CustomEvent', 'KeyboardEvent']);
const BOOL = new Set(['<', '>', '<=', '>=', '===', '!==', '==', '!=', 'in', 'instanceof']);

export function parseSim(html) {
  const m = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(x => x[1]).sort((a, b) => b.length - a.length)[0];
  const ast = acorn.parse(m, { ecmaVersion: 2023, sourceType: 'script' });
  const block = ast.body.length === 1 && ast.body[0].type === 'BlockStatement' ? ast.body[0].body : ast.body;
  return { src: m, body: block };
}

const str = s => `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\$/g, '\\$').replace(/\n/g, '\\n').replace(/\r/g, '\\r')}'`;
function patNames(p, out = []) {
  if (!p) return out;
  if (p.type === 'Identifier') out.push(p.name);
  else if (p.type === 'ArrayPattern') p.elements.forEach(e => patNames(e, out));
  else if (p.type === 'ObjectPattern') p.properties.forEach(q => patNames(q.type === 'RestElement' ? q.argument : q.value, out));
  else if (p.type === 'AssignmentPattern') patNames(p.left, out);
  else if (p.type === 'RestElement') patNames(p.argument, out);
  return out;
}

export function collect(body) {
  const top = new Map(), effects = [], assigned = new Set();
  for (const n of body) {
    if (n.type === 'FunctionDeclaration') top.set(n.id.name, { kind: 'fn', node: n, pos: n.start });
    else if (n.type === 'VariableDeclaration') for (const d of n.declarations) {
      if (d.id.type !== 'Identifier') throw new Error('top-level pattern at ' + n.start);
      const fn = d.init && /FunctionExpression$/.test(d.init.type);
      top.set(d.id.name, { kind: fn ? 'fn' : 'var', node: fn ? d.init : d.init, pos: d.start, isConst: n.kind === 'const' });
    } else effects.push(n);
  }
  const walk = n => { if (!n || typeof n !== 'object') return; if (Array.isArray(n)) return n.forEach(walk); if (n.type === 'AssignmentExpression' && n.left.type === 'Identifier') assigned.add(n.left.name); for (const k in n) if (k !== 'type' && n[k] && typeof n[k] === 'object') walk(n[k]); };
  walk(body);
  for (const [k, v] of top) if (v.kind === 'fn' && !v.isConst && v.node.type !== 'FunctionDeclaration' && assigned.has(k)) v.kind = 'var';
  return { top, effects };
}

export class Emitter {
  constructor(top, hooks, src) { this.top = top; this.hooks = hooks; this.src = src; this.scopes = []; this.refs = new Set(); this.unknown = new Map(); this.tmp = 0; }
  id(n) { return RESERVED.has(n) ? n + '_' : n.startsWith('_') ? 'u' + n : n; }
  local(n) { return this.scopes.some(s => s.has(n)); }
  // how a name is read
  name(n, pos) {
    if (this.local(n)) return this.id(n);
    if (n === 'undefined') return 'null';
    if (n === 'NaN') return 'double.nan'; if (n === 'Infinity') return 'double.infinity';
    if (STUBS[n]) return STUBS[n];
    if (HOST.has(n) && !this.top.has(n) && !this.hooks.has(n)) return `jsHost('${n}')`;
    if (this.hooks.has(n)) return `jsHookFn('${n}')`;
    if (this.top.has(n)) { this.refs.add(n); return this.id(n); }
    if (['String', 'Number', 'Boolean'].includes(n)) return `js${n}Fn`;
    this.unknown.set(n, this.src.slice(Math.max(0, pos - 50), pos + 40).replace(/\s+/g, ' '));
    return `jsUnknown('${n}')`;
  }
  // ---- expressions
  test(n) { // as a Dart bool
    if (n.type === 'LogicalExpression' && n.operator !== '??') return `(${this.test(n.left)} ${n.operator} ${this.test(n.right)})`;
    if (n.type === 'UnaryExpression' && n.operator === '!') return `!${this.test(n.argument)}`;
    if (n.type === 'BinaryExpression' && BOOL.has(n.operator)) return this.expr(n);
    return `jsT(${this.expr(n)})`;
  }
  args(l) { return `[${l.map(a => this.el(a)).join(', ')}]`; }
  el(a) { return !a ? 'null' : a.type === 'SpreadElement' ? `...jsIter(${this.expr(a.argument)})` : this.expr(a); }
  // after ?. the rest of the chain gives up quietly too
  inChain(n) { return (n.type === 'MemberExpression' || n.type === 'CallExpression') && (n.optional || this.inChain(n.type === 'CallExpression' ? n.callee : n.object)); }
  // a function can carry values: render.pop = 1
  obj(n) { return n.type === 'Identifier' && !this.local(n.name) && !this.hooks.has(n.name) && this.top.get(n.name)?.kind === 'fn' ? `jsProps('${n.name}')` : this.expr(n); }
  key(m) { return m.computed ? this.expr(m.property) : str(m.property.name); }
  expr(n) {
    switch (n.type) {
      case 'Literal': return n.regex ? `jsRe(${str(n.regex.pattern)}, '${n.regex.flags}')` : typeof n.value === 'string' ? str(n.value) : n.value === null ? 'null' : typeof n.value === 'number' ? (Number.isInteger(n.value) ? (Math.abs(n.value) < 2 ** 53 ? String(BigInt(n.value)) : n.value + '') : String(n.value)) : String(n.value);
      case 'TemplateLiteral': return `'${n.quasis.map((q, i) => str(q.value.cooked).slice(1, -1) + (i < n.expressions.length ? `\${jsStr(${this.expr(n.expressions[i])})}` : '')).join('')}'`;
      case 'Identifier': return this.name(n.name, n.start);
      case 'ArrayExpression': return `<dynamic>[${n.elements.map(e => this.el(e)).join(', ')}]`;
      case 'ObjectExpression': return `<String, dynamic>{${n.properties.map(p => p.type === 'SpreadElement' ? `...jsObj(${this.expr(p.argument)})` : `${p.computed ? `jsStr(${this.expr(p.key)})` : str(String(p.key.name ?? p.key.value))}: ${this.expr(p.value)}`).join(', ')}}`;
      case 'ArrowFunctionExpression': case 'FunctionExpression': return this.fn(n);
      case 'ConditionalExpression': return `(${this.test(n.test)} ? ${this.expr(n.consequent)} : ${this.expr(n.alternate)})`;
      case 'LogicalExpression': return n.operator === '??' ? `(${this.expr(n.left)} ?? ${this.expr(n.right)})` : `${n.operator === '&&' ? 'jsAnd' : 'jsOr'}(${this.expr(n.left)}, () => ${this.expr(n.right)})`;
      case 'BinaryExpression': { if (n.operator === 'instanceof') return `(${this.expr(n.left)} is ${n.right.name})`; const a = this.expr(n.left), b = this.expr(n.right); if (n.operator === '!==') return `!jsEq(${a}, ${b})`; if (n.operator === '!=') return `!jsLoose(${a}, ${b})`; const f = BIN[n.operator]; if (!f) throw new Error('op ' + n.operator); return `${f}(${a}, ${b})`; }
      case 'UnaryExpression':
        if (n.operator === '!') return `!${this.test(n.argument)}`;
        if (n.operator === '-') return n.argument.type === 'Literal' ? `-${this.expr(n.argument)}` : `jsNeg(${this.expr(n.argument)})`;
        if (n.operator === '+') return `jsNum(${this.expr(n.argument)})`;
        if (n.operator === 'typeof') return `jsTypeof(${this.expr(n.argument)})`;
        if (n.operator === 'delete') return `jsDelete(${this.expr(n.argument.object)}, ${this.key(n.argument)})`;
        if (n.operator === 'void') return n.argument.type === 'Literal' ? 'null' : `jsSeq([${this.expr(n.argument)}, null])`;
        throw new Error('unary ' + n.operator);
      case 'UpdateExpression': { const v = this.assign(n.argument, `jsAdd(${this.expr(n.argument)}, ${n.operator === '++' ? 1 : -1})`); return n.prefix ? `(${v})` : `jsSub(${v}, ${n.operator === '++' ? 1 : -1})`; }
      case 'AssignmentExpression': return this.assignment(n);
      case 'AwaitExpression': return `(await jsAwait(${this.expr(n.argument)}))`;
      case 'SequenceExpression': return `jsSeq([${n.expressions.map(e => this.expr(e)).join(', ')}])`;
      case 'MemberExpression':
        if (n.object.type === 'Identifier' && n.object.name === 'Math' && !this.local('Math')) { if (!MATH.has(n.property.name)) throw new Error('Math.' + n.property.name); return `jsMath('${n.property.name}')`; }
        return `${n.optional || this.inChain(n.object) ? 'jsOptGet' : 'jsGet'}(${this.obj(n.object)}, ${this.key(n)})`;
      case 'ChainExpression': return this.expr(n.expression);
      case 'CallExpression': return this.call(n);
      case 'NewExpression': { const c = n.callee.name; if (['Set', 'Map', 'WeakMap', 'WeakSet', 'RegExp', 'Date', 'Promise', 'Error', 'Array'].includes(c)) return `jsNew${c}(${this.args(n.arguments)})`; if (HOSTNEW.has(c)) return `jsHostNew('${c}', ${this.args(n.arguments)})`; this.unknown.set('new ' + c, this.src.slice(n.start, n.start + 60)); return `jsUnknown('new ${c}')`; }
      case 'SpreadElement': throw new Error('spread');
    }
    throw new Error(`${n.type} at ${this.src.slice(n.start, n.start + 80)}`);
  }
  call(n) {
    const c = n.callee, a = this.args(n.arguments);
    if (c.type === 'Identifier') {
      if (this.local(c.name)) return `jsCall(${this.id(c.name)}, ${a})`;
      if (this.hooks.has(c.name)) return `jsHook('${c.name}', ${a})`;
      if (this.top.has(c.name)) { this.refs.add(c.name); return this.top.get(c.name).kind === 'fn' ? `${this.id(c.name)}(${a})` : `jsCall(${this.id(c.name)}, ${a})`; }
      if (['String', 'Number', 'parseInt', 'parseFloat', 'isNaN', 'Array', 'Boolean'].includes(c.name)) return `js${c.name[0].toUpperCase() + c.name.slice(1)}Fn(${a})`;
      return `jsCall(${this.name(c.name, c.start)}, ${a})`;
    }
    if (c.type === 'MemberExpression') {
      if (c.object.type === 'Identifier' && !this.local(c.object.name)) {
        const o = c.object.name;
        if (o === 'Math') { if (!MATH.has(c.property.name)) throw new Error('Math.' + c.property.name); return `jsMath('${c.property.name}', ${a})`; }
        if (o === 'performance') return 'jsNow()';
        if (o === 'Promise') return `jsPromise('${c.property.name}', ${a})`;
        if (o === 'Uint8Array') return `jsArray('${c.property.name}', ${a})`;
        if (['Object', 'Array', 'JSON', 'Number', 'String', 'Date'].includes(o)) return `js${o}('${c.property.name}', ${a})`;
      }
      return `jsInvoke(${this.obj(c.object)}, ${this.key(c)}, ${a}${n.optional || c.optional || this.inChain(c.object) ? ', true' : ''})`;
    }
    return `jsCall(${this.expr(c)}, ${a})`;
  }
  assign(t, v) { // v is Dart text
    if (t.type === 'Identifier') { if (this.local(t.name)) return `${this.id(t.name)} = ${v}`; if (this.top.has(t.name)) { this.refs.add(t.name); return `${this.id(t.name)} = ${v}`; } return `jsUnknown('set ${t.name}')`; }
    if (t.type === 'MemberExpression' && t.object.name === 'Math') return `jsSetRandom(${v})`;
    if (t.type === 'MemberExpression') return `jsSet(${this.obj(t.object)}, ${this.key(t)}, ${v})`;
    throw new Error('assign to ' + t.type);
  }
  assignment(n) {
    const l = n.left;
    if (/Pattern$/.test(l.type)) { const t = `d${++this.tmp}$`; return `(() { final dynamic ${t} = ${this.expr(n.right)}; ${this.destruct(l, t)} return ${t}; })()`; }
    if (n.operator === '=') return `(${this.assign(l, this.expr(n.right))})`;
    const op = n.operator.slice(0, -1);
    if (op === '||' || op === '&&' || op === '??') return `(${op === '||' ? 'jsOr' : op === '&&' ? 'jsAnd' : 'jsNullish'}(${this.expr(l)}, () => ${this.assign(l, this.expr(n.right))}))`;
    return `(${this.assign(l, `${BIN[op]}(${this.expr(l)}, ${this.expr(n.right)})`)})`;
  }
  // statements that put the parts of [from] in variables
  destruct(p, from) {
    if (p.type === 'AssignmentPattern') return this.destruct(p.left, `(${from} ?? ${this.expr(p.right)})`);
    if (p.type === 'Identifier' || p.type === 'MemberExpression') return this.assign(p, from) + ';';
    if (p.type === 'ArrayPattern') { const t = `d${++this.tmp}$`; return `final ${t} = jsIter(${from});` + p.elements.map((e, i) => !e ? '' : e.type === 'RestElement' ? this.destruct(e.argument, `jsRest(${t}, ${i})`) : this.destruct(e, `jsArg(${t}, ${i})`)).join(' '); }
    if (p.type === 'ObjectPattern') { const t = `d${++this.tmp}$`; return `final dynamic ${t} = ${from};` + p.properties.map(q => q.type === 'RestElement' ? this.destruct(q.argument, `jsOmit(${t}, [${p.properties.filter(x => x.key).map(x => str(x.key.name ?? x.key.value)).join(', ')}])`) : this.destruct(q.value, `jsGet(${t}, ${q.computed ? this.expr(q.key) : str(String(q.key.name ?? q.key.value))})`)).join(' '); }
    throw new Error('pattern ' + p.type);
  }
  params(f) { // opens the scope of the function
    const names = f.params.flatMap(p => patNames(p)); this.scopes.push(new Set(names));
    let s = names.length ? `dynamic ${names.map(x => this.id(x)).join(', ')}; ` : '';
    f.params.forEach((p, i) => { s += p.type === 'RestElement' ? this.destruct(p.argument, `jsRest(a$, ${i})`) : this.destruct(p, `jsArg(a$, ${i})`); });
    return s;
  }
  fnBody(f) { if (f.generator) throw new Error('generator'); const p = this.params(f), b = f.body.type === 'BlockStatement' ? this.block(f.body.body) + ' return null;' : `return ${this.expr(f.body)};`; this.scopes.pop(); return `${f.async ? 'async ' : ''}{ ${p}${b} }`; }
  fn(f) { return `((List<dynamic> a$) ${this.fnBody(f)})`; }
  // ---- statements
  block(l) { // the declarations come first, so that functions can use names that are set later
    const names = [], fns = [];
    for (const s of l) { if (s.type === 'VariableDeclaration') s.declarations.forEach(d => patNames(d.id, names)); if (s.type === 'FunctionDeclaration') { names.push(s.id.name); fns.push(s); } }
    this.scopes.push(new Set(names));
    let o = names.length ? `dynamic ${[...new Set(names)].map(x => this.id(x)).join(', ')};\n` : '';
    for (const f of fns) o += `${this.id(f.id.name)} = ${this.fn(f)};\n`;
    for (const s of l) if (s.type !== 'FunctionDeclaration') o += this.stmt(s) + '\n';
    this.scopes.pop(); return o;
  }
  body(s) { return s.type === 'BlockStatement' ? `{ ${this.block(s.body)} }` : `{ ${this.block([s])} }`; }
  decl(s) { return s.declarations.map(d => d.init ? this.destruct(d.id, this.expr(d.init)) : d.id.type === 'Identifier' ? `${this.id(d.id.name)} = null;` : '').join(' '); }
  stmt(s) {
    switch (s.type) {
      case 'ExpressionStatement': { let e = this.expr(s.expression); return e + ';'; }
      case 'VariableDeclaration': return this.decl(s);
      case 'ReturnStatement': return `return ${s.argument ? this.expr(s.argument) : 'null'};`;
      case 'IfStatement': return `if (${this.test(s.test)}) ${this.body(s.consequent)}${s.alternate ? ` else ${s.alternate.type === 'IfStatement' ? this.stmt(s.alternate) : this.body(s.alternate)}` : ''}`;
      case 'BlockStatement': return `{ ${this.block(s.body)} }`;
      case 'ForStatement': {
        const names = s.init && s.init.type === 'VariableDeclaration' ? s.init.declarations.flatMap(d => patNames(d.id)) : []; this.scopes.push(new Set(names));
        let pre = '', init = '';
        if (names.length) { if (s.init.declarations.every(d => d.id.type === 'Identifier')) init = 'dynamic ' + s.init.declarations.map(d => `${this.id(d.id.name)} = ${d.init ? this.expr(d.init) : 'null'}`).join(', '); else { pre = `dynamic ${names.map(x => this.id(x)).join(', ')}; ${this.decl(s.init)}`; } } else if (s.init) init = this.expr(s.init);
        const r = `${pre ? '{ ' + pre : ''}${s.label || ''}for (${init}; ${s.test ? this.test(s.test) : ''}; ${s.update ? this.expr(s.update) : ''}) ${this.body(s.body)}${pre ? ' }' : ''}`; this.scopes.pop(); return r; }
      case 'ForOfStatement': { const p = s.left.type === 'VariableDeclaration' ? s.left.declarations[0].id : s.left, names = s.left.type === 'VariableDeclaration' ? patNames(p) : [], t = `e${++this.tmp}$`, it = this.expr(s.right); this.scopes.push(new Set(names)); const r = `for (final dynamic ${t} in jsIter(${it})) { ${names.length ? `dynamic ${names.map(x => this.id(x)).join(', ')}; ` : ''}${this.destruct(p, t)} ${this.body(s.body)} }`; this.scopes.pop(); return r; }
      case 'ForInStatement': { const p = s.left.declarations[0].id, t = `e${++this.tmp}$`, it = this.expr(s.right); this.scopes.push(new Set(patNames(p))); const r = `for (final dynamic ${t} in jsObject('keys', [${it}])) { dynamic ${this.id(p.name)} = ${t}; ${this.body(s.body)} }`; this.scopes.pop(); return r; }
      case 'WhileStatement': return `while (${this.test(s.test)}) ${this.body(s.body)}`;
      case 'DoWhileStatement': return `do ${this.body(s.body)} while (${this.test(s.test)});`;
      case 'BreakStatement': return `break${s.label ? ' ' + s.label.name : ''};`;
      case 'ContinueStatement': return `continue${s.label ? ' ' + s.label.name : ''};`;
      case 'LabeledStatement': return `${s.label.name}:\n${this.stmt(s.body)}`;
      case 'EmptyStatement': return '';
      case 'ThrowStatement': return `throw jsStr(${this.expr(s.argument)});`;
      case 'TryStatement': { let r = `try ${this.body(s.block)}`; if (s.handler) { const p = s.handler.param ? patNames(s.handler.param) : []; this.scopes.push(new Set(p)); r += ` catch (${p[0] ? this.id(p[0]) : 'e$'}) ${this.body(s.handler.body)}`; this.scopes.pop(); } if (s.finalizer) r += ` finally ${this.body(s.finalizer)}`; return r; }
    }
    throw new Error(`${s.type}: ${this.src.slice(s.start, s.start + 80)}`);
  }
}

// the Dart text for the wanted names and everything they use
export function port({ src, body }, roots, hooks, skipEffects = []) {
  if (roots === '*') roots = [...collect(body).top.keys()].filter(k => !hooks.includes(k));
  const { top, effects } = collect(body), E = new Emitter(top, new Set(hooks), src), done = new Map(), todo = [...roots], from = new Map();
  for (const r of roots) if (!top.has(r)) throw new Error(`The simulation has no ${r} any more`);
  const fx = []; let left = effects.map((n, i) => ({ n, i }));
  for (;;) {
    while (todo.length) {
      const k = todo.pop(); if (done.has(k) || E.hooks.has(k)) continue; const t = top.get(k); E.refs = new Set(); const u0 = new Set(E.unknown.keys());
      let out; try { out = t.kind === 'fn' ? `dynamic ${E.id(k)}(List<dynamic> a$) ${E.fnBody(t.node)}` : `dynamic ${E.id(k)}${t.node ? ` = ${E.expr(t.node)}` : ''};`; } catch (e) { E.unknown.set(`[${k}] ${e.message}`, from.get(k) || ''); out = ''; E.scopes = []; }
      for (const u of E.unknown.keys()) if (!u0.has(u)) E.unknown.set(u, `in ${k} (used by ${from.get(k) || 'root'}): ${E.unknown.get(u)}`);
      done.set(k, { pos: t.pos, out }); for (const r of E.refs) { if (!from.has(r)) from.set(r, k); todo.push(r); }
    }
    // statements that fill in the tables: kept when everything they touch is part of the port already
    const keep = []; let grew = false;
    for (const e of left) {
      const P = new Emitter(top, E.hooks, src); let out; try { out = P.stmt(e.n); } catch (x) { E.unknown.set(`[start] ${x.message}`, ''); continue; }
      if (skipEffects.some(s => src.slice(e.n.start, e.n.end).includes(s))) continue;
      if (P.unknown.size) { for (const [k, v] of P.unknown) E.unknown.set(k, v); continue; } const r = [...P.refs]; if (!r.length) continue;
      const target = r.filter(x => done.has(x)); if (target.length && r.every(x => done.has(x) || top.get(x).kind === 'fn' || true) && target.length >= Math.min(1, r.length)) { fx.push({ pos: e.n.start, out }); r.forEach(x => { if (!done.has(x)) { todo.push(x); from.set(x, 'effect'); grew = true; } }); } else keep.push(e);
    }
    left = keep; if (!grew && !todo.length) break;
  }
  fx.sort((a, b) => a.pos - b.pos);
  return { code: [...done.values()].sort((a, b) => a.pos - b.pos).map(x => x.out).join('\n\n'), init: fx.map(x => x.out).join('\n'), names: [...done.keys()], unknown: E.unknown, hooksUsed: [...E.hooks] };
}
