// GENERATED from the simulation's audio/ by tool/sim_port/audio.mjs. Do not edit.
// ignore_for_file: type=lint
// dart format off
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_label, unused_element

import 'js.dart';
import 'lines.g.dart';

dynamic $(List<dynamic> a$) { dynamic id; id = jsArg(a$, 0);return jsInvoke(jsHost('document'), 'getElementById', [id]); }

dynamic KEY = 'starRescueSound.v1';

dynamic wait(List<dynamic> a$) { dynamic ms; ms = jsArg(a$, 0);return jsNewPromise([((List<dynamic> a$) { dynamic r; r = jsArg(a$, 0);return jsCall(jsHost('setTimeout'), [r, ms]); })]); }

dynamic pick(List<dynamic> a$) { dynamic a; a = jsArg(a$, 0);return jsGet(a, jsMath('floor', [jsMul(jsMath('random', []), jsGet(a, 'length'))])); }

dynamic age(List<dynamic> a$) { dynamic s;
s = jsInvoke(jsHost('StarApp'), 'save', []);
return ((jsT(s) && jsT(jsGet(s, 'setup'))) ? jsOr(jsGet(s, 'age'), () => null) : null);
 return null; }

dynamic O = jsObject('assign', [<String, dynamic>{'read': 'auto', 'sfx': true, 'music': true, 'voice': '', 'mute': false}, jsCall(((List<dynamic> a$) { try { return jsJSON('parse', [jsInvoke(jsHost('localStorage'), 'getItem', [KEY])]);
 } catch (e) { return <String, dynamic>{};
 }
 return null; }), [])]);

dynamic store(List<dynamic> a$) { try { jsInvoke(jsHost('localStorage'), 'setItem', [KEY, jsJSON('stringify', [O])]);
 } catch (e) {  }
 return null; }

dynamic auto(List<dynamic> a$) { return jsOr(jsEq(jsGet(O, 'read'), 'on'), () => jsAnd(jsEq(jsGet(O, 'read'), 'auto'), () => jsLe(jsOr(age([]), () => 6), 9))); }

dynamic started = false;

dynamic SFX = <String, dynamic>{'tap': 1, 'open': 1, 'right': 1, 'wrong': 1, 'star': 1, 'starland': 1, 'hint': 1, 'hit': 1, 'win': 1, 'rankup': 1, 'chest': 1, 'found': 1, 'scan': 1, 'blocked': 1, 'fuel': 1, 'whale': 1, 'poof': 1, 'land': 1, 'warp': 1, 'boost': 1, 'hyper': 1, 'worm': 1, 'comet': 1, 'rainbow': 1, 'cackle': 1, 'storm': 1, 'beam': 1, 'giggle': 1, 'n72': 1, 'n74': 1, 'n76': 1, 'n77': 1, 'n79': 1, 'n81': 1};

dynamic lastAt = <String, dynamic>{};

dynamic sfx(List<dynamic> a$) { dynamic name; name = jsArg(a$, 0);dynamic now;
if ((((jsT(jsGet(O, 'mute')) || !jsT(jsGet(O, 'sfx'))) || !jsT(started)) || !jsT(jsGet(SFX, name)))) { return null;
 }
now = jsNow();
if (jsGt(jsGet(lastAt, name), jsSub(now, 60))) { return null;
 }
(jsSet(lastAt, name, now));
jsInvoke(jsHost('StarApp'), 'effect', [name]);
 return null; }

dynamic asking(List<dynamic> a$) { return !!jsT(jsInvoke(jsHost('document'), 'querySelector', ['#view .eq, #view .mcard'])); }

dynamic menu(List<dynamic> a$) { if (jsT(jsGet($(['travel']), 'className'))) { return false;
 }
if (jsT(jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']))) { return !jsT(jsInvoke(jsHost('document'), 'querySelector', ['#sheetIn .eq']));
 }
return jsAnd(jsAnd(!jsT(asking([])), () => !jsT($(['vp']))), () => !jsT($(['wv'])));
 return null; }

dynamic loud(List<dynamic> a$) { return (jsT(jsGet(O, 'mute')) ? 0 : (jsT(menu([])) ? 0.5 : 0.8)); }

dynamic level = -1;

dynamic master = -1;

dynamic musicTick(List<dynamic> a$) { dynamic all, want;
if (!jsT(started)) { return null;
 }
all = loud([]);
if (!jsEq(all, master)) { (master = all);
jsInvoke(jsHost('StarApp'), 'loud', [all]);
 }
want = (((jsT(jsGet(O, 'mute')) || !jsT(jsGet(O, 'music'))) || jsT(jsGet(jsHost('document'), 'hidden'))) ? 0 : (jsT(talking([])) ? 0.16 : (jsT(jsInvoke(jsHost('document'), 'querySelector', ['#view .fb, #view .eq, #sheet.on .ans'])) ? 0.35 : 0.8)));
if (!jsEq(want, level)) { (level = want);
jsInvoke(jsHost('StarApp'), 'music', [want]);
 }
 return null; }

dynamic start(List<dynamic> a$) { if (jsT(started)) { return null;
 }
(started = true);
(master = loud([]));
jsInvoke(jsHost('StarApp'), 'loud', [master]);
jsCall(jsHost('setInterval'), [musicTick, 250]);
 return null; }

dynamic job = 0;

dynamic current = null;

dynamic idle = true;

dynamic CLIPS = <String, dynamic>{'yes': 1};

dynamic clip(List<dynamic> a$) { dynamic t; t = jsArg(a$, 0);return jsInvoke(jsHost('StarApp'), 'clip', [t]); }

dynamic sound(List<dynamic> a$) { dynamic c; c = jsArg(a$, 0);return jsInvoke(jsHost('StarApp'), 'ready', [c]); }

dynamic voices(List<dynamic> a$) { return jsInvoke(jsHost('StarApp'), 'voices', []); }

dynamic voice(List<dynamic> a$) { return jsInvoke(jsHost('StarApp'), 'voice', [jsGet(O, 'voice')]); }

dynamic talking(List<dynamic> a$) { return !jsT(idle); }

dynamic playClip(List<dynamic> a$) async { dynamic c, me; c = jsArg(a$, 0);me = jsArg(a$, 1);dynamic p;
p = jsInvoke(jsHost('StarApp'), 'play', [c, ((List<dynamic> a$) { return jsEq(me, job); })]);
(current = 1);
return p;
 return null; }

dynamic speak(List<dynamic> a$) { dynamic text; text = jsArg(a$, 0);(current = 1);
return jsInvoke(jsHost('StarApp'), 'speak', [text, jsGet(O, 'voice')]);
 return null; }

dynamic mute(List<dynamic> a$) { dynamic on; on = jsArg(a$, 0);(jsSet(O, 'mute', on));
store([]);
if (jsT(on)) { hush([]);
 }
if (jsT(started)) { musicTick([]);
 }
showMute([]);
if (!jsT(on)) { sfx(['tap']);
 }
 return null; }

dynamic hush(List<dynamic> a$) { jsSub(job = jsAdd(job, 1), 1);
(idle = true);
if (jsT(current)) { jsInvoke(jsHost('StarApp'), 'stop', []);
 }
(current = null);
jsInvoke(jsInvoke(jsHost('document'), 'querySelectorAll', ['.sayNow']), 'forEach', [((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);return jsInvoke(jsGet(e, 'classList'), 'remove', ['sayNow']); })]);
mark([]);
 return null; }

dynamic say(List<dynamic> a$) async { dynamic parts; parts = jsRest(a$, 0);dynamic me, list;
(parts = jsInvoke(jsInvoke(parts, 'flat', []), 'filter', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsAnd(p, () => jsOr(jsGet(p, 't'), () => jsEq(jsTypeof(p), 'string'))); })]));
if (!jsT(jsGet(parts, 'length'))) { return null;
 }
jsInvoke(jsGet(API, 'log'), 'push', [jsInvoke(jsInvoke(parts, 'map', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsOr(jsGet(p, 't'), () => p); })]), 'join', [' '])]);
if (jsGt(jsGet(jsGet(API, 'log'), 'length'), 200)) { jsInvoke(jsGet(API, 'log'), 'shift', []);
 }
hush([]);
if (((!jsT(started) || jsT(jsGet(O, 'mute'))) || jsEq(jsGet(O, 'read'), 'off'))) { return null;
 }
me = (job = jsAdd(job, 1));
(idle = false);
mark([]);
(await jsAwait(wait([60])));
list = jsInvoke(parts, 'map', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);dynamic t;
t = jsOr(jsGet(p, 't'), () => p);
return <String, dynamic>{'el': jsGet(p, 'el'), 'bits': jsInvoke(jsInvoke((jsT(clip([t])) ? <dynamic>[t] : jsOr(jsInvoke(t, 'match', [jsRe('[^.!?…]+[.!?…]*', 'g')]), () => <dynamic>[t])), 'map', [((List<dynamic> a$) { dynamic k; k = jsArg(a$, 0);return jsInvoke(k, 'trim', []); })]), 'filter', [((List<dynamic> a$) { dynamic k; k = jsArg(a$, 0);return jsInvoke(jsRe('[\\p{L}\\d]', 'u'), 'test', [k]); })])};
 return null; })]);
jsInvoke(jsInvoke(jsInvoke(list, 'flatMap', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsGet(p, 'bits'); })]), 'slice', [0, 12]), 'forEach', [((List<dynamic> a$) { dynamic k; k = jsArg(a$, 0);return jsAnd(clip([k]), () => jsInvoke(sound([clip([k])]), 'catch', [((List<dynamic> a$) {  return null; })])); })]);
for (final dynamic e1$ in jsIter(list)) { dynamic p; p = e1$; { if (jsT(jsGet(p, 'el'))) { jsInvoke(jsGet(jsGet(p, 'el'), 'classList'), 'add', ['sayNow']);
 }
for (final dynamic e2$ in jsIter(jsGet(p, 'bits'))) { dynamic k; k = e2$; { dynamic c;
if (!jsEq(me, job)) { return null;
 }
c = clip([k]);
if ((!(jsT(c) && jsT((await jsAwait(playClip([c, me]))))) && jsEq(me, job))) { jsInvoke(jsGet(API, 'device'), 'push', [k]);
(await jsAwait(speak([k])));
 }
 } }
if (jsT(jsGet(p, 'el'))) { jsInvoke(jsGet(jsGet(p, 'el'), 'classList'), 'remove', ['sayNow']);
 }
 } }
if (jsEq(me, job)) { (idle = true);
mark([]);
 }
 return null; }

dynamic mark(List<dynamic> a$) { jsInvoke(jsInvoke(jsHost('document'), 'querySelectorAll', ['.sayBtn']), 'forEach', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return jsInvoke(jsGet(b, 'classList'), 'toggle', ['on', !jsT(idle)]); })]);
 return null; }

dynamic missing = jsNewSet([]);

dynamic plain(List<dynamic> a$) { dynamic el; el = jsArg(a$, 0);dynamic c;
c = jsInvoke(el, 'cloneNode', [true]);
jsInvoke(jsInvoke(c, 'querySelectorAll', ['sup']), 'forEach', [((List<dynamic> a$) { dynamic s; s = jsArg(a$, 0);(jsSet(s, 'textContent', jsAdd(' ', jsGet(s, 'textContent'))));
 return null; })]);
jsInvoke(jsInvoke(c, 'querySelectorAll', ['br']), 'forEach', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return jsInvoke(b, 'replaceWith', [' ']); })]);
return jsInvoke(jsInvoke(jsGet(c, 'textContent'), 'replace', [jsRe('\\s+', 'g'), ' ']), 'trim', []);
 return null; }

dynamic own(List<dynamic> a$) { return jsGet(jsOr(jsGet(jsOr(jsInvoke(jsHost('StarApp'), 'save', []), () => <String, dynamic>{}), 'myplanet'), () => <String, dynamic>{}), 'name'); }

dynamic tr(List<dynamic> a$) { dynamic el; el = jsArg(a$, 0);dynamic t, r;
if ((jsT(el) && jsEq((jsEq(jsTypeof(el), 'string') ? el : plain([el])), own([])))) { return '';
 }
t = (jsEq(jsTypeof(el), 'string') ? el : plain([el])); r = jsInvoke(StarLinesSV, 'tr', [t]);
if (jsEq(r, null)) { if (jsT(t)) { jsInvoke(missing, 'add', [t]);
 }
return '';
 }
return r;
 return null; }

dynamic label(List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);dynamic lines, rows;
if (jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['ans']))) { return jsAnd(jsInvoke(StarLinesSV, 'words', [plain([b])]), () => jsOr(jsInvoke(StarLinesSV, 'tr', [plain([b])]), () => jsInvoke(StarLinesSV, 'words', [plain([b])])));
 }
if (jsT(jsGet(jsGet(b, 'dataset'), 'obage'))) { return jsAdd(jsGet(jsGet(b, 'dataset'), 'obage'), ' år');
 }
if (jsEq(jsGet(jsGet(b, 'dataset'), 'intro'), '0')) { return 'Hör berättelsen igen';
 }
if (jsEq(jsGet(jsGet(b, 'dataset'), 'act'), 'fuel')) { return 'Bränsle';
 }
if (jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['av']))) { return 'Mitt gäng';
 }
if ((jsT(jsGet(jsGet(b, 'dataset'), 'lvl')) || jsT(jsInvoke(jsRe('^(walk|lvl|daily|quests)\$', ''), 'test', [jsGet(jsGet(b, 'dataset'), 'act')])))) { return jsAdd(jsAdd(tr([jsInvoke(b, 'querySelector', ['b'])]), '. '), tr([jsInvoke(b, 'querySelector', ['.small'])]));
 }
if (jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['mcard']))) { return card([b]);
 }
if (jsT(jsGet(jsGet(b, 'dataset'), 'ep'))) { return tr([jsInvoke(b, 'querySelector', ['b'])]);
 }
if (jsT(jsGet(jsGet(b, 'dataset'), 'jump'))) { return tr([jsInvoke(b, 'querySelector', ['b'])]);
 }
if (jsT(jsGet(jsGet(b, 'dataset'), 'item'))) { return jsInvoke(jsInvoke(jsInvoke(<dynamic>[...jsIter(jsGet(b, 'children'))], 'map', [((List<dynamic> a$) { dynamic c; c = jsArg(a$, 0);return tr([c]); })]), 'filter', [jsBooleanFn]), 'join', [', ']);
 }
lines = ((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);dynamic own, k;
own = jsInvoke(<dynamic>[...jsIter(jsGet(e, 'childNodes'))], 'some', [((List<dynamic> a$) { dynamic n; n = jsArg(a$, 0);return jsAnd(jsEq(jsGet(n, 'nodeType'), 3), () => jsInvoke(jsGet(n, 'textContent'), 'trim', [])); })]); k = jsInvoke(<dynamic>[...jsIter(jsGet(e, 'children'))], 'filter', [((List<dynamic> a$) { dynamic c; c = jsArg(a$, 0);return tr([c]); })]);
return ((jsT(own) || !jsT(jsGet(k, 'length'))) ? <dynamic>[tr([e])] : (jsGt(jsGet(k, 'length'), 1) ? jsInvoke(k, 'map', [((List<dynamic> a$) { dynamic c; c = jsArg(a$, 0);return tr([c]); })]) : jsCall(lines, [jsGet(k, 0)])));
 return null; }); rows = jsCall(lines, [b]);
if (jsGt(jsGet(rows, 'length'), 1)) { return jsInvoke(jsInvoke(rows, 'map', [((List<dynamic> a$) { dynamic r; r = jsArg(a$, 0);return jsInvoke(r, 'replace', [jsRe('[.]\$', ''), '']); })]), 'join', ['. ']);
 }
return jsOr(jsOr(tr([b]), () => jsAnd(jsInvoke(b, 'getAttribute', ['aria-label']), () => tr([jsInvoke(b, 'getAttribute', ['aria-label'])]))), () => '');
 return null; }

dynamic S = jsGet(StarLinesSV, 'SCREEN');

dynamic question(List<dynamic> a$) { dynamic root, answers; root = jsArg(a$, 0);answers = (jsArg(a$, 1) ?? '.ans');dynamic eq, shown, solved, q, own, pic, html, e, story, ask, sizes, opts;
eq = jsInvoke(root, 'querySelector', ['.eq']);
if ((!jsT(eq) || !jsT(jsInvoke(root, 'querySelector', [answers])))) { return null;
 }
shown = jsInvoke(eq, 'cloneNode', [true]);
solved = jsInvoke(root, 'querySelector', ['.ans.ok']);
if (jsT(solved)) { dynamic s;
s = jsInvoke(<dynamic>[...jsIter(jsInvoke(shown, 'querySelectorAll', ['span']))], 'pop', []);
if (jsT(s)) { (jsSet(s, 'textContent', '?'));
 }
 }
q = jsInvoke(<dynamic>[...jsIter(jsInvoke(root, 'querySelectorAll', ['p']))], 'find', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsAnd(jsAnd(jsGet(p, 'nextElementSibling'), () => jsOr(jsOr(jsEq(jsGet(p, 'nextElementSibling'), eq), () => jsInvoke(jsGet(p, 'nextElementSibling'), 'contains', [eq])), () => jsEq(jsGet(p, 'parentElement'), jsGet(eq, 'parentElement')))), () => jsEq(jsGet(jsGet(p, 'style'), 'fontWeight'), '700')); })]);
own = (((jsT(jsInvoke(root, 'querySelector', ['[data-lock]'])) && jsGt(jsGet(jsGet(shown, 'children'), 'length'), 1)) && jsEq(jsGet(jsGet(shown, 'lastElementChild'), 'tagName'), 'DIV')) ? jsGet(shown, 'lastElementChild') : null); pic = (jsT(own) ? jsGet(shown, 'innerHTML') : '');
if (jsT(own)) { jsInvoke(<dynamic>[...jsIter(jsGet(shown, 'childNodes'))], 'forEach', [((List<dynamic> a$) { dynamic n; n = jsArg(a$, 0);return jsAnd(!jsEq(n, own), () => jsInvoke(n, 'remove', [])); })]);
 }
html = jsInvoke(jsGet(shown, 'innerHTML'), 'replace', [jsRe('<span[^>]*>|<\\/span>', 'g'), '']); e = jsInvoke(StarLinesSV, 'equation', [html]); story = (jsT(q) ? tr([q]) : '');
ask = (jsT(jsInvoke(jsRe('^Vilken bild stämmer', ''), 'test', [story])) ? <dynamic>[story, e] : ((jsT(story) && ((jsT(jsInvoke(jsRe('\\d', ''), 'test', [story])) && !jsT(jsInvoke(jsRe('^Räkna med', ''), 'test', [story]))) || (jsT(jsInvoke(jsRe('[?]\$', ''), 'test', [story])) && !jsT(jsInvoke(jsRe('\\d', ''), 'test', [e]))))) ? <dynamic>[story] : (jsT(jsInvoke(jsRe('^(Vad är x|Hur många procent)', ''), 'test', [story])) ? <dynamic>[e, story] : jsInvoke(<dynamic>[e, story], 'reverse', []))));
sizes = jsInvoke(jsInvoke(jsInvoke(<dynamic>[...jsIter(jsInvoke(root, 'querySelectorAll', ['svg text']))], 'map', [((List<dynamic> a$) { dynamic t; t = jsArg(a$, 0);return jsInvoke(jsGet(t, 'textContent'), 'trim', []); })]), 'filter', [((List<dynamic> a$) { dynamic t; t = jsArg(a$, 0);return jsInvoke(jsRe('\\d', ''), 'test', [t]); })]), 'map', [jsGet(StarLinesSV, 'words')]);
if (jsT(jsGet(sizes, 'length'))) { jsInvoke(ask, 'push', [jsAdd(jsAdd((jsGt(jsGet(sizes, 'length'), 1) ? jsAdd(jsInvoke(jsInvoke(sizes, 'slice', [0, -1]), 'join', [', ']), ' och ') : ''), jsGet(sizes, jsSub(jsGet(sizes, 'length'), 1))), '.')]);
 }
opts = jsInvoke(<dynamic>[...jsIter(jsInvoke(root, 'querySelectorAll', [answers]))], 'filter', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return !jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['no'])); })]);
return <String, dynamic>{'key': jsAdd(jsAdd(jsAdd(pic, html), '|'), story), 'ask': ask, 'opts': opts, 'wrong': jsGet(jsInvoke(root, 'querySelectorAll', [jsAdd(answers, '.no')]), 'length'), 'solved': solved};
 return null; }

dynamic readOpts(List<dynamic> a$) { dynamic q; q = jsArg(a$, 0);return (jsT(jsInvoke(jsRe('^Vilken (är ett? |bild stämmer)', ''), 'test', [jsOr(jsInvoke(jsGet(q, 'ask'), 'find', [jsBooleanFn]), () => '')])) ? <dynamic>[] : jsInvoke(jsGet(q, 'opts'), 'flatMap', [((List<dynamic> a$) { dynamic b, i; b = jsArg(a$, 0);i = jsArg(a$, 1);return <dynamic>[((jsT(i) && jsEq(i, jsSub(jsGet(jsGet(q, 'opts'), 'length'), 1))) ? jsGet(S, 'or') : null), <String, dynamic>{'t': label([b]), 'el': b}]; })])); }

dynamic NEWS = jsRe('( hjälper dig!| väntar| skyddade dig!| slog till!)\$|^Superskottet är laddat!\$|^SUPERSKOTT!\$', '');

dynamic news(List<dynamic> a$) { dynamic root; root = jsArg(a$, 0);dynamic b;
b = jsInvoke(root, 'querySelector', ['.fb b']);
return ((jsT(b) && jsT(jsInvoke(NEWS, 'test', [jsGet(b, 'textContent')]))) ? jsGet(b, 'textContent') : '');
 return null; }

dynamic doneText(List<dynamic> a$) { dynamic root; root = jsArg(a$, 0);dynamic p, t;
p = jsInvoke(root, 'querySelector', ['.fb p']); t = (jsT(p) ? jsGet(p, 'textContent') : '');
return (jsT(jsInvoke(jsRe('^(Rätt på första|Ingen stjärna|\\+\\d)', ''), 'test', [t])) ? '' : tr([t]));
 return null; }

dynamic Q = <String, dynamic>{'key': null, 'wrong': 0, 'done': false};

dynamic lastScreen = '';

dynamic flown = false;

dynamic handleQuestion(List<dynamic> a$) { dynamic q, root, intro; q = jsArg(a$, 0);root = jsArg(a$, 1);intro = jsArg(a$, 2);dynamic n, h;
if ((!jsEq(jsGet(q, 'key'), jsGet(Q, 'key')) || (jsT(jsGet(Q, 'done')) && !jsT(jsGet(q, 'solved'))))) { dynamic mud;
(Q = <String, dynamic>{'key': jsGet(q, 'key'), 'wrong': jsGet(q, 'wrong'), 'done': false, 'hint': false, 'news': news([root])});
hush([]);
mud = jsInvoke(root, 'querySelector', ['.mudin p']);
if (jsT(auto([]))) { say([intro, jsAnd(mud, () => tr([mud])), jsGet(q, 'ask')]);
 }
return null;
 }
if ((jsT(jsGet(q, 'solved')) && !jsT(jsGet(Q, 'done')))) { dynamic first, more, n, mud;
(jsSet(Q, 'done', true));
hush([]);
first = !jsT(jsGet(q, 'wrong'));
sfx(['right']);
more = ((jsEq(jsGet(root, 'id'), 'sheetIn') && jsT(jsInvoke(root, 'querySelector', ['[data-lock]']))) ? 'Rätt! Nu landar vi.' : null);
n = news([root]); mud = jsInvoke(root, 'querySelector', ['.mudin']);
(jsSet(Q, 'news', n));
if (jsT(auto([]))) { say([jsOr(more, () => (jsT(mud) ? (jsT(jsInvoke(jsGet(mud, 'classList'), 'contains', ['gsti'])) ? jsOr(jsInvoke(doneText([root]), 'replace', [jsRe('^Där satt den!\$', ''), '']), () => tr([jsInvoke(jsGet(jsInvoke(root, 'querySelector', ['.fb b']), 'textContent'), 'replace', [jsRe(' \\+\\d.*\$', ''), ''])])) : hintText([root])) : (jsT(n) ? tr([n]) : jsOr(doneText([root]), () => (jsT(first) ? pick([jsGet(S, 'praise')]) : 'Där satt den!')))))]);
 }
return null;
 }
if (jsGt(jsGet(q, 'wrong'), jsGet(Q, 'wrong'))) { dynamic n;
(jsSet(Q, 'wrong', jsGet(q, 'wrong')));
(jsSet(Q, 'hint', true));
hush([]);
sfx(['wrong']);
n = news([root]);
(jsSet(Q, 'news', n));
if (jsT(jsInvoke(jsRe('skyddade', ''), 'test', [n]))) { return say2([<dynamic>[tr([n]), hintText([root])]]);
 }
say2([(jsT(hintText([root])) ? <dynamic>[jsGet(S, 'no'), hintText([root])] : <dynamic>['Inte riktigt. Försök igen!'])]);
return null;
 }
n = news([root]);
if (!jsEq(n, jsGet(Q, 'news'))) { (jsSet(Q, 'news', n));
if (jsT(n)) { return say2([<dynamic>[tr([n]), hintText([root])]]);
 }
 }
h = jsInvoke(root, 'querySelector', ['.fb b']);
if (((jsT(h) && jsT(jsInvoke(jsRe('ledtråd', 'i'), 'test', [jsGet(h, 'textContent')]))) && !jsT(jsGet(Q, 'hint')))) { (jsSet(Q, 'hint', true));
sfx(['hint']);
say2([<dynamic>[jsGet(S, 'hint'), hintText([root])]]);
 }
 return null; }

dynamic card(List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);dynamic h;
if (!jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['up']))) { return jsInvoke(b, 'getAttribute', ['aria-label']);
 }
h = jsGet(jsGet(b, 'firstElementChild'), 'innerHTML');
return (((jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['q'])) && jsT(jsInvoke(jsRe('\\d', ''), 'test', [h]))) && !jsT(jsInvoke(jsRe('^Tärningarna', ''), 'test', [h]))) ? jsInvoke(StarLinesSV, 'equation', [(jsT(jsInvoke(jsRe('[=?]', ''), 'test', [h])) ? h : jsAdd(h, ' = ?'))]) : tr([b]));
 return null; }

dynamic gameQuestion(List<dynamic> a$) { dynamic v; v = jsArg(a$, 0);return (jsT(jsInvoke(v, 'querySelector', ['#mfield'])) ? question([v, '.mrock']) : (jsT(jsInvoke(v, 'querySelector', ['#tclock'])) ? question([v]) : null)); }

dynamic height(List<dynamic> a$) { dynamic v; v = jsArg(a$, 0);return jsNum(jsInvoke(jsOr(jsInvoke(jsOr(jsInvoke(v, 'querySelector', ['[aria-label^="Tornet är"]']), () => v), 'getAttribute', ['aria-label']), () => ''), 'replace', [jsRe('\\D', 'g'), ''])); }

dynamic G = null;

dynamic how = '';

dynamic tooClose = false;

dynamic handleGame(List<dynamic> a$) { dynamic v; v = jsArg(a$, 0);dynamic cards, q, tag, claw, train, fly, n, h, key, msg;
cards = <dynamic>[...jsIter(jsInvoke(v, 'querySelectorAll', ['.mcard']))];
if (jsT(jsGet(cards, 'length'))) { dynamic up, ok, fresh;
up = jsInvoke(cards, 'filter', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return jsAnd(jsInvoke(jsGet(b, 'classList'), 'contains', ['up']), () => !jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['ok']))); })]); ok = jsGet(jsInvoke(cards, 'filter', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return jsInvoke(jsGet(b, 'classList'), 'contains', ['ok']); })]), 'length');
if ((!jsT(G) || !jsT(jsGet(G, 'cards')))) { (G = <String, dynamic>{'cards': true, 'up': <dynamic>[], 'ok': 0});
say2([tr([jsInvoke(<dynamic>[...jsIter(jsInvoke(v, 'querySelectorAll', ['p.dim']))], 'pop', [])])]);
return null;
 }
fresh = jsInvoke(up, 'filter', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return !jsT(jsInvoke(jsGet(G, 'up'), 'includes', [jsGet(jsGet(b, 'dataset'), 'mc')])); })]);
if (jsGt(ok, jsGet(G, 'ok'))) { sfx(['right']);
 } else if ((!jsT(jsGet(up, 'length')) && jsGt(jsGet(jsGet(G, 'up'), 'length'), 1))) { sfx(['wrong']);
 }
(jsSet(G, 'up', jsInvoke(up, 'map', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return jsGet(jsGet(b, 'dataset'), 'mc'); })])));
(jsSet(G, 'ok', ok));
if (jsT(jsGet(fresh, 'length'))) { sfx(['open']);
say2([<String, dynamic>{'t': card([jsGet(fresh, 0)]), 'el': jsGet(fresh, 0)}]);
 }
return null;
 }
q = gameQuestion([v]); tag = jsAnd(jsInvoke(v, 'querySelector', ['h1.disp']), () => jsInvoke(v, 'querySelector', ['p.small > span[style*="#FFC93C"]']));
if (!jsT(q)) { return null;
 }
claw = jsInvoke(v, 'querySelector', ['.kwon']); train = jsInvoke(v, 'querySelector', ['.tfield']);
if ((jsT(train) && jsT(jsInvoke(v, 'querySelector', ['.mrock.ok'])))) { return null;
 }
fly = jsInvoke(v, 'querySelector', ['#fship']); n = (jsT(fly) ? jsAdd(jsGet(jsInvoke(v, 'querySelectorAll', ['.shd.g.on']), 'length'), 1) : jsOr(jsGet(jsOr(jsInvoke(jsInvoke(<dynamic>[...jsIter(jsInvoke(v, 'querySelectorAll', ['p']))], 'map', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsInvoke(jsGet(p, 'textContent'), 'match', [jsRe('^Meteor (\\d+) av', '')]); })]), 'find', [jsBooleanFn]), () => <dynamic>[]), 1), () => (jsT(claw) ? jsAdd('k', jsGet(jsInvoke(claw, 'querySelectorAll', ['.on']), 'length')) : (jsT(train) ? jsAdd('t', jsGet(jsInvoke(v, 'querySelectorAll', ['.tcar']), 'length')) : '')))); h = height([v]); key = jsAdd(jsOr(n, () => ''), jsGet(q, 'key')); msg = (jsT($(['gmsg'])) ? jsGet($(['gmsg']), 'textContent') : '');
if ((!jsT(G) || !jsEq(jsGet(G, 'key'), key))) { dynamic twist, tell;
twist = jsAnd(jsAnd(!jsT(G), () => tag), () => jsAdd(tr([tag]), '.'));
(G = <String, dynamic>{'key': key, 'h': h, 'wrong': 0});
hush([]);
tell = jsAnd(jsAnd(fly, () => !jsEq(msg, how)), () => !jsT(jsInvoke(jsGet($(['sheetIn']), 'textContent'), 'includes', [msg])));
(how = (jsT(fly) ? msg : ''));
say2([<dynamic>[twist, jsAnd(tell, () => tr([msg])), ...jsIter(jsGet(q, 'ask'))]]);
return null;
 }
if (jsGt(h, jsGet(G, 'h'))) { (jsSet(G, 'h', h));
hush([]);
sfx([(jsEq(h, 10) ? 'rankup' : 'right')]);
return null;
 }
if (jsT(jsInvoke(jsRe('^Den landade', ''), 'test', [msg]))) { if (!jsT(jsGet(G, 'landed'))) { (jsSet(G, 'landed', true));
hush([]);
sfx(['hit']);
say2([<dynamic>['Den landade! Svaret var:', jsInvoke(StarLinesSV, 'words', [jsInvoke(jsInvoke(msg, 'replace', [jsRe('^.*Svaret var ', ''), '']), 'replace', [jsRe('\\.\$', ''), ''])])]]);
 }
return null;
 }
if (jsGt(jsGet(q, 'wrong'), jsGet(G, 'wrong'))) { (jsSet(G, 'wrong', jsGet(q, 'wrong')));
hush([]);
sfx(['wrong']);
say2([<dynamic>[jsGet(S, 'no'), tr([jsInvoke(msg, 'replace', [jsRe('^Inte riktigt\\.\\s*', ''), ''])])]]);
 }
 return null; }

dynamic goNear = '';

dynamic stormOn = false;

dynamic laughAt = 0;

dynamic gameTick(List<dynamic> a$) { dynamic mx, now, m, near, b, n;
mx = jsAnd(!!jsT(jsInvoke(jsHost('document'), 'querySelector', ['#view .ans.mixd'])), () => !jsT(jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']))); now = jsNow();
if ((jsT(mx) && !jsT(stormOn))) { (stormOn = true);
sfx(['storm']);
jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { return sfx(['cackle']); }), 600]);
(laughAt = jsAdd(now, 6000));
 } else if ((jsT(mx) && jsGt(now, laughAt))) { if (!jsT(talking([]))) { sfx(['cackle']);
 }
(laughAt = jsAdd(jsAdd(now, 5000), jsMul(jsMath('random', []), 3000)));
 }
if (!jsT(mx)) { (stormOn = false);
 }
if (((jsT(G) && !jsT(jsGet(G, 'hit'))) && jsT(jsInvoke(jsHost('document'), 'querySelector', ['.mrock.ok'])))) { (jsSet(G, 'hit', true));
hush([]);
sfx(['right']);
 }
m = jsAnd(G, () => $(['gmsg'])); near = jsAnd(!!jsT(m), () => jsInvoke(jsRe('^Stenarna kom för nära', ''), 'test', [jsGet(m, 'textContent')]));
if ((jsT(near) && !jsT(tooClose))) { say2([tr([m])]);
 }
(tooClose = near);
b = $(['gameBtn']); n = ((jsT(b) && !jsEq(jsGet(jsGet(b, 'style'), 'display'), 'none')) ? jsGet(b, 'textContent') : '');
if (jsEq(n, goNear)) { return null;
 }
(goNear = n);
if ((jsT(n) && !jsT(jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on'])))) { sfx(['hint']);
if (!jsT(talking([]))) { say2([tr([n])]);
 }
 }
 return null; }

dynamic say2(List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);if (jsT(auto([]))) { say([p]);
 }
 return null; }

dynamic hintText(List<dynamic> a$) { dynamic root; root = jsArg(a$, 0);dynamic fb;
fb = jsOr(jsOr(jsInvoke(root, 'querySelector', ['.fb p']), () => jsInvoke(root, 'querySelector', ['.orbi p'])), () => jsInvoke(jsInvoke(<dynamic>[...jsIter(jsInvoke(root, 'querySelectorAll', ['p']))], 'reverse', []), 'find', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsInvoke(jsRe('^Inte riktigt', ''), 'test', [jsGet(p, 'textContent')]); })]));
return (jsT(fb) ? jsInvoke(tr([fb]), 'replace', [jsRe('^Inte riktigt\\.\\s*', ''), '']) : '');
 return null; }

dynamic sheetParts(List<dynamic> a$) { dynamic r, out, levels;
r = $(['sheetIn']); out = <dynamic>[]; levels = <dynamic>[...jsIter(jsInvoke(r, 'querySelectorAll', ['[data-lvl]']))];
if (jsT(jsGet(levels, 'length'))) { dynamic hi;
hi = jsInvoke(r, 'querySelector', ['p.small']);
return <dynamic>[(jsT(jsInvoke(jsRe('^Välkommen', ''), 'test', [jsGet(hi, 'textContent')])) ? jsAdd(tr([hi]), '!') : null), tr([jsInvoke(r, 'querySelector', ['h2'])]), ...jsIter(jsInvoke(levels, 'map', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return <String, dynamic>{'t': label([b]), 'el': b}; })])), tr([jsInvoke(<dynamic>[...jsIter(jsInvoke(r, 'querySelectorAll', ['p.small.dim']))], 'pop', [])])];
 }
jsInvoke(jsInvoke(r, 'querySelectorAll', ['h2, p, .q .grow']), 'forEach', [((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);dynamic t;
if (jsT(jsInvoke(e, 'closest', ['button, .stat3, [style*="overflow:auto"]']))) { return null;
 }
if (((jsT(jsInvoke(jsGet(e, 'classList'), 'contains', ['small'])) && !jsT(jsInvoke(jsGet(e, 'classList'), 'contains', ['dim']))) && !jsEq(jsGet(e, 'textContent'), 'Nytt rekord!'))) { return null;
 }
t = tr([e]);
if (jsT(t)) { jsInvoke(out, 'push', [t]);
 }
 return null; })]);
return out;
 return null; }

dynamic planetName(List<dynamic> a$) { dynamic h;
h = jsInvoke(jsHost('document'), 'querySelector', ['.phead h1']);
return (jsT(h) ? jsInvoke(StarLinesSV, 'name', [jsInvoke(jsGet(h, 'textContent'), 'trim', [])]) : '');
 return null; }

dynamic screenLines(List<dynamic> a$) { dynamic v, ob, head, img, h1, k;
v = $(['view']); ob = jsInvoke(v, 'querySelector', ['.ob[data-say]']);
if (jsT(ob)) { return <String, dynamic>{'id': jsAdd('ob', jsGet(jsGet(ob, 'dataset'), 'step')), 'auto': jsInvoke(jsGet(jsGet(ob, 'dataset'), 'say'), 'split', ['|'])};
 }
if (jsT($(['vp']))) { return <String, dynamic>{'id': 'galaxy', 'auto': <dynamic>[], 'full': <dynamic>[jsGet(S, 'galaxy'), jsAnd(nearName([]), () => jsInvoke(S, 'land', [nearName([])]))]};
 }
head = jsInvoke(v, 'querySelector', ['.phead']);
if (jsT(head)) { dynamic st, cur;
st = jsInvoke(jsInvoke(v, 'querySelector', ['.orbi p']), 'cloneNode', [true]);
jsAnd(jsInvoke(st, 'querySelector', ['b']), () => jsInvoke(jsInvoke(st, 'querySelector', ['b']), 'remove', []));
cur = jsInvoke(v, 'querySelector', ['.mis.cur .grow']);
return <String, dynamic>{'id': jsAdd('planet', planetName([])), 'auto': <dynamic>[jsAdd(planetName([]), '!'), tr([st]), jsGet(S, 'start')], 'full': <dynamic>[jsAdd(planetName([]), '.'), tr([st]), jsAnd(cur, () => jsAdd(jsAdd('Nästa uppdrag är: ', jsOr(tr([cur]), () => jsInvoke(StarLinesSV, 'name', [jsGet(cur, 'textContent')]))), '.')), jsGet(S, 'start')]};
 }
if (jsT($(['wv']))) { dynamic t;
t = jsInvoke(jsInvoke(jsInvoke(jsInvoke(<dynamic>[...jsIter(jsInvoke(v, 'querySelectorAll', ['p']))], 'filter', [((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);return !jsT(jsInvoke(e, 'closest', ['#wv'])); })]), 'map', [tr]), 'filter', [jsBooleanFn]), 'pop', []);
return <String, dynamic>{'id': jsAdd('walk', tr([jsInvoke(v, 'querySelector', ['h1'])])), 'auto': <dynamic>[t], 'full': <dynamic>[t, jsAnd($(['radarT']), () => jsAdd('Radarn säger: ', jsInvoke(jsInvoke(jsGet($(['radarT']), 'textContent'), 'toLowerCase', []), 'replace', [jsRe('!?\$', ''), '.'])))]};
 }
img = jsInvoke(v, 'querySelector', ['[aria-label\$="av 3 stjärnor"]']);
if ((jsT(img) && !jsT(jsInvoke(v, 'querySelector', ['.phead'])))) { dynamic h, b, un, lu;
h = jsGet(jsInvoke(v, 'querySelector', ['h1']), 'textContent'); b = jsInvoke(h, 'match', [jsRe('^Du besegrade (.+)!\$', '')]); un = jsInvoke(<dynamic>[...jsIter(jsInvoke(v, 'querySelectorAll', ['.card']))], 'find', [((List<dynamic> a$) { dynamic c; c = jsArg(a$, 0);return jsInvoke(jsRe('^Ny väg öppen', ''), 'test', [jsGet(c, 'textContent')]); })]); lu = jsInvoke(<dynamic>[...jsIter(jsInvoke(v, 'querySelectorAll', ['.card p']))], 'find', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsInvoke(jsRe('^Luma: ', ''), 'test', [jsGet(p, 'textContent')]); })]);
return <String, dynamic>{'id': 'result', 'auto': <dynamic>[(jsT(b) ? jsInvoke(S, 'bossDone', [jsInvoke(StarLinesSV, 'name', [jsGet(b, 1)])]) : null), jsInvoke(S, 'done', [jsGet(jsInvoke(img, 'getAttribute', ['aria-label']), 0)]), jsAnd(lu, () => tr([lu])), jsAnd(un, () => tr([un]))]};
 }
h1 = jsInvoke(v, 'querySelector', ['h1']); k = jsAnd(h1, () => jsGet(<String, dynamic>{'Skepp och dräkt': 'hangar', 'Butiken': 'shop'}, jsGet(h1, 'textContent')));
return (jsT(k) ? <String, dynamic>{'id': k, 'auto': <dynamic>[jsGet(S, k)], 'full': <dynamic>[jsGet(S, k), ...jsIter(everything([v]))]} : <String, dynamic>{'id': 'none', 'auto': <dynamic>[], 'full': (jsT(h1) ? <dynamic>[<String, dynamic>{'t': tr([h1]), 'el': h1}, ...jsIter(everything([v]))] : null)});
 return null; }

dynamic everything(List<dynamic> a$) { dynamic v; v = jsArg(a$, 0);return jsInvoke(jsInvoke(<dynamic>[...jsIter(jsInvoke(v, 'querySelectorAll', ['.scr h2, .scr p, .scr .stat3 > div, .scr b, .scr button']))], 'filter', [((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);return jsAnd(jsAnd(jsAnd(jsAnd(!jsT(jsInvoke(e, 'closest', ['.soundBox, nav, .hud, .muteBtn, .stat3 p'])), () => !(jsEq(jsGet(e, 'tagName'), 'B') && jsT(jsInvoke(e, 'closest', ['h2, p, .stat3'])))), () => jsOr(jsEq(jsGet(e, 'tagName'), 'BUTTON'), () => !jsT(jsInvoke(e, 'closest', ['button'])))), () => jsGet(e, 'offsetParent')), () => !jsT(jsInvoke(jsRe('Dra för att flytta', ''), 'test', [jsOr(jsInvoke(e, 'getAttribute', ['aria-label']), () => '')]))); })]), 'map', [((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);return <String, dynamic>{'t': (jsEq(jsGet(e, 'tagName'), 'BUTTON') ? label([e]) : text([e])), 'el': e}; })]); }

dynamic text(List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);return (jsT(jsInvoke(e, 'matches', ['.stat3 > div'])) ? jsInvoke(jsInvoke(<dynamic>[...jsIter(jsGet(e, 'children'))], 'map', [((List<dynamic> a$) { dynamic c; c = jsArg(a$, 0);return tr([c]); })]), 'join', [' ']) : tr([e])); }

dynamic nearName(List<dynamic> a$) { dynamic b;
b = $(['landBtn']);
return (((jsT(b) && !jsEq(jsGet(jsGet(b, 'style'), 'display'), 'none')) && jsT(jsInvoke(jsGet(b, 'textContent'), 'startsWith', ['Landa på ']))) ? jsInvoke(StarLinesSV, 'name', [jsInvoke(jsGet(b, 'textContent'), 'slice', [9])]) : '');
 return null; }

dynamic BUBBLE = '<svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 3.5h14a2.5 2.5 0 012.5 2.5v8a2.5 2.5 0 01-2.5 2.5h-7L7 21v-4.5H5A2.5 2.5 0 012.5 14V6A2.5 2.5 0 015 3.5z" fill="currentColor"/><path d="M10 6.5v7l5.5-3.5z" fill="#3DDCFF"/></svg>';

dynamic SPK(List<dynamic> a$) { dynamic on; on = jsArg(a$, 0);return jsAdd(jsAdd('<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9.5v5h3.5L12 18.5v-13L7.5 9.5z" fill="currentColor"/>', (jsT(on) ? '<path d="M15.5 9a4 4 0 010 6M18 6.5a8 8 0 010 11"/>' : '<path d="M16 9.5l5 5M21 9.5l-5 5"/>')), '</svg>'); }

dynamic sayB = null;

dynamic speaker(List<dynamic> a$) { dynamic host, off; host = jsArg(a$, 0);off = jsArg(a$, 1);dynamic m;
m = jsInvoke(jsHost('document'), 'createElement', ['i']);
(jsSet(m, 'className', 'sayMark'));
(jsSet(m, 'hidden', true));
if (jsT(off)) { (jsSet(jsGet(m, 'dataset'), 'off', 1));
 }
jsInvoke(host, 'appendChild', [m]);
 return null; }

dynamic sayPlace(List<dynamic> a$) { dynamic on, m, hide;
if (!jsT(sayB)) { (sayB = jsInvoke(jsHost('document'), 'createElement', ['button']));
(jsSet(sayB, 'className', 'sayBtn'));
(jsSet(sayB, 'type', 'button'));
jsInvoke(sayB, 'setAttribute', ['aria-label', 'Läs upp']);
(jsSet(sayB, 'innerHTML', BUBBLE));
jsInvoke($(['phone']), 'appendChild', [sayB]);
 }
on = jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']); m = jsInvoke((jsT(on) ? $(['sheetIn']) : $(['view'])), 'querySelector', ['.sayMark']);
hide = jsOr(jsOr(!jsT(m), () => !!jsT(jsGet(jsGet(m, 'dataset'), 'off'))), () => jsAnd(on, () => !!jsT(jsInvoke(jsHost('document'), 'querySelector', ['#saga.film']))));
if (!jsEq(jsGet(sayB, 'hidden'), hide)) { (jsSet(sayB, 'hidden', hide));
 }
 return null; }

dynamic muteBtn(List<dynamic> a$) { dynamic host, pos, before; host = jsArg(a$, 0);pos = jsArg(a$, 1);before = jsArg(a$, 2);dynamic b;
b = jsInvoke(jsHost('document'), 'createElement', ['button']);
(jsSet(b, 'className', 'muteBtn'));
(jsSet(b, 'type', 'button'));
if (jsT(pos)) { (jsSet(jsGet(b, 'style'), 'cssText', pos));
 }
jsInvoke(host, 'insertBefore', [b, jsOr(before, () => null)]);
showMute([]);
 return null; }

dynamic showMute(List<dynamic> a$) { dynamic c;
jsInvoke(jsInvoke(jsHost('document'), 'querySelectorAll', ['.muteBtn']), 'forEach', [((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);jsInvoke(jsGet(b, 'classList'), 'toggle', ['off', jsGet(O, 'mute')]);
(jsSet(b, 'innerHTML', SPK([!jsT(jsGet(O, 'mute'))])));
jsInvoke(b, 'setAttribute', ['aria-label', (jsT(jsGet(O, 'mute')) ? 'Sätt på ljudet' : 'Stäng av ljudet')]);
 return null; })]);
c = $(['snAll']);
if (jsT(c)) { (jsSet(c, 'checked', !jsT(jsGet(O, 'mute'))));
 }
jsInvoke(jsGet($(['phone']), 'classList'), 'toggle', ['readOff', jsEq(jsGet(O, 'read'), 'off')]);
 return null; }

dynamic readAll(List<dynamic> a$) { dynamic open, root, q, g, gq, ob, s;
if (jsT(jsGet(O, 'mute'))) { return note(['Ljudet är av. Tryck på den röda högtalaren för att sätta på det.']);
 }
if (jsT(talking([]))) { return hush([]);
 }
if ((!jsT(voice([])) && !jsT(jsGet(jsObject('keys', [CLIPS]), 'length')))) { note(['Den här enheten har ingen svensk röst. Lägg till svenska i enhetens talinställningar.']);
return null;
 }
open = jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']); root = (jsT(open) ? $(['sheetIn']) : $(['view'])); q = question([root]);
if (jsT(q)) { return say([jsGet(q, 'ask'), ((jsT(jsGet(Q, 'hint')) && !jsT(jsGet(q, 'solved'))) ? hintText([root]) : null), (jsT(jsGet(q, 'solved')) ? null : readOpts([q]))]);
 }
if (jsT(open)) { return say([sheetParts([])]);
 }
g = $(['view']); gq = gameQuestion([g]);
if (jsT(gq)) { return say([jsGet(gq, 'ask'), readOpts([gq])]);
 }
if (jsT(jsInvoke(g, 'querySelector', ['#bfield']))) { return say([<dynamic>[jsAdd(tr([jsInvoke(g, 'querySelector', ['.card b'])]), '.'), hintText([g])]]);
 }
if (jsT(jsInvoke(g, 'querySelector', ['.mcard']))) { return say([jsInvoke(<dynamic>[...jsIter(jsInvoke(g, 'querySelectorAll', ['p']))], 'map', [tr])]);
 }
ob = $(['obT']);
if (jsT(ob)) { return say([tr([ob])]);
 }
s = screenLines([]);
say([jsOr(jsGet(s, 'full'), () => jsGet(s, 'auto'))]);
 return null; }

dynamic note(List<dynamic> a$) { dynamic t; t = jsArg(a$, 0);dynamic e;
e = jsInvoke(jsHost('document'), 'createElement', ['div']);
jsInvoke(e, 'setAttribute', ['role', 'status']);
(jsSet(jsGet(e, 'style'), 'cssText', 'position:absolute;left:16px;right:16px;top:120px;z-index:70;background:#F5F3FF;color:#14182f;border-radius:16px;padding:12px 16px;font-weight:700'));
(jsSet(e, 'textContent', t));
jsInvoke($(['phone']), 'appendChild', [e]);
jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { return jsInvoke(e, 'remove', []); }), 6000]);
 return null; }

dynamic settings(List<dynamic> a$) { dynamic lite; lite = jsArg(a$, 0);dynamic vs, cur, row, chk, sel, esc;
vs = voices([]); cur = voice([]);
row = ((List<dynamic> a$) { dynamic id, t, c; id = jsArg(a$, 0);t = jsArg(a$, 1);c = jsArg(a$, 2);return '<div class="set"><label for="${jsStr(id)}">${jsStr(t)}</label>${jsStr(c)}</div>'; }); chk = ((List<dynamic> a$) { dynamic id, on; id = jsArg(a$, 0);on = jsArg(a$, 1);return '<input type="checkbox" id="${jsStr(id)}" ${jsStr((jsT(on) ? 'checked' : ''))}>'; }); sel = ((List<dynamic> a$) { dynamic id, o, v; id = jsArg(a$, 0);o = jsArg(a$, 1);v = jsArg(a$, 2);return '<select id="${jsStr(id)}" class="sel" style="max-width:190px">${jsStr(jsInvoke(jsInvoke(o, 'map', [((List<dynamic> a$) { dynamic k, t; final d3$ = jsIter(jsArg(a$, 0));k = jsArg(d3$, 0); t = jsArg(d3$, 1);return '<option value="${jsStr(k)}" ${jsStr((jsEq(k, v) ? 'selected' : ''))}>${jsStr(t)}</option>'; })]), 'join', ['']))}</select>'; });
esc = ((List<dynamic> a$) { dynamic s; s = jsArg(a$, 0);return jsInvoke(s, 'replace', [jsRe('[&<>"]', 'g'), ((List<dynamic> a$) { dynamic c; c = jsArg(a$, 0);return jsGet(<String, dynamic>{'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}, c); })]); });
return '<h2 class="disp" style="font-size:20px">Röst och ljud</h2>${jsStr(jsCall(row, ['snAll', 'Allt ljud', jsCall(chk, ['snAll', !jsT(jsGet(O, 'mute'))])]))}${jsStr(jsCall(row, ['snRead', 'Läs upp', jsCall(sel, ['snRead', <dynamic>[<dynamic>['auto', '5 till 9 år'], <dynamic>['on', 'Alltid'], <dynamic>['tap', 'Bara när man trycker'], <dynamic>['off', 'Av']], jsGet(O, 'read')])]))}${jsStr(jsCall(row, ['snFx', 'Ljudeffekter', jsCall(chk, ['snFx', jsGet(O, 'sfx')])]))}${jsStr(jsCall(row, ['snMu', 'Musik', jsCall(chk, ['snMu', jsGet(O, 'music')])]))}\n      ${jsStr((jsT(lite) ? '${jsStr(jsCall(row, ['snVo', 'Enhetens röst', (jsT(jsGet(vs, 'length')) ? jsCall(sel, ['snVo', jsInvoke(vs, 'map', [((List<dynamic> a$) { dynamic v; v = jsArg(a$, 0);return <dynamic>[jsCall(esc, [jsGet(v, 'name')]), jsCall(esc, [jsInvoke(jsGet(v, 'name'), 'replace', [jsRe('^Microsoft ', ''), ''])])]; })]), (jsT(cur) ? jsCall(esc, [jsGet(cur, 'name')]) : '')]) : '<span>Finns inte här</span>')]))}<button class="btn dk" id="snTest" type="button">Prova rösten</button><p class="small mut">Appen använder aldrig mikrofonen. Orbis röst är inspelad. Det som inte är inspelat än läses med enhetens egen röst.</p>' : ''))}';
 return null; }

dynamic busy = false;

dynamic decorate(List<dynamic> a$) { dynamic v, scr, si, on;
(busy = true);
v = $(['view']); scr = jsGet(v, 'firstElementChild');
if ((jsT(scr) && !jsT(jsInvoke(v, 'querySelector', ['.sayMark'])))) { dynamic card;
card = jsInvoke(v, 'querySelector', ['.fb']);
if (jsT(card)) { speaker([card]);
muteBtn([jsGet(jsInvoke(v, 'querySelector', ['[role=progressbar]']), 'parentElement')]);
 } else if (jsT(jsInvoke(jsGet(scr, 'classList'), 'contains', ['lite']))) { dynamic b, at;
b = jsInvoke(jsHost('document'), 'createElement', ['div']);
(jsSet(b, 'className', 'box soundBox'));
(jsSet(b, 'innerHTML', settings([true])));
at = jsInvoke(scr, 'querySelector', ['#sndHere']);
if (jsT(at)) { jsInvoke(at, 'replaceWith', [b]);
 }
speaker([scr, true]);
 } else { dynamic hud;
if (jsEq(jsGet(jsCall(jsHost('getComputedStyle'), [scr]), 'position'), 'static')) { (jsSet(jsGet(scr, 'style'), 'position', 'relative'));
 }
hud = jsInvoke(scr, 'querySelector', ['.hud']);
if (jsT(jsInvoke(v, 'querySelector', ['.agegrid']))) { (jsSet(jsGet(jsInvoke(scr, 'querySelector', ['h1']), 'style'), 'fontSize', '25px'));
 }
if (jsT(hud)) { muteBtn([hud, '', jsInvoke(hud, 'querySelector', ['.chip, [class*=chip]'])]);
 } else { muteBtn([scr, 'position:absolute;z-index:6;right:14px;top:14px']);
 }
speaker([scr]);
 }
 }
si = $(['sheetIn']); on = jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']);
if (((jsT(on) && jsT(jsGet(si, 'firstElementChild'))) && !jsT(jsInvoke(si, 'querySelector', ['.sayMark'])))) { speaker([si, !!jsT(jsInvoke(si, 'querySelector', ['form']))]);
 }
sayPlace([]);
jsInvoke(seen, 'takeRecords', []);
(busy = false);
 return null; }

dynamic sheetKey = '';

dynamic look(List<dynamic> a$) { dynamic on, q, s, was;
if (jsT(busy)) { return null;
 }
decorate([]);
on = jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']);
if (jsT(on)) { dynamic q, key, t;
q = question([$(['sheetIn'])]);
if (jsT(q)) { dynamic h, lock, first;
(sheetKey = '');
h = jsInvoke($(['sheetIn']), 'querySelector', ['h2']); lock = jsInvoke($(['sheetIn']), 'querySelector', ['[data-lock]']); first = jsInvoke(jsRe('· 1 (av|of) |kapsel', 'i'), 'test', [(jsT(jsInvoke($(['sheetIn']), 'querySelector', ['p.small'])) ? jsGet(jsInvoke($(['sheetIn']), 'querySelector', ['p.small']), 'textContent') : '')]);
return handleQuestion([q, $(['sheetIn']), (jsT(lock) ? tr([h]) : (jsT(first) ? <dynamic>[tr([h]), ...jsIter(jsInvoke(jsInvoke(<dynamic>[...jsIter(jsInvoke($(['sheetIn']), 'querySelectorAll', ['p.dim.small']))], 'slice', [0, 1]), 'map', [tr]))] : null))]);
 }
key = jsGet($(['sheetIn']), 'textContent');
if (jsEq(key, sheetKey)) { return null;
 }
(sheetKey = key);
t = key;
sfx([(jsT(jsInvoke(jsRe('rymdvalen!', ''), 'test', [t])) ? 'whale' : (jsT(jsInvoke(jsRe('Nu är du ', ''), 'test', [t])) ? 'rankup' : (jsT(jsInvoke(jsRe('^Robotkompis|Skattkistan!|hemlig skatt!|kometen!', ''), 'test', [t])) ? 'chest' : (jsT(jsInvoke(jsRe('Virrvarret sprang', ''), 'test', [t])) ? 'poof' : (jsT(jsInvoke(jsRe('vaknade!|är klart?!|är räddad!|är borta!|klarade dig igenom|är din!|är öppet!|på kartan!|Kapitel \\d klart', ''), 'test', [t])) ? 'win' : 'open')))))]);
if (jsT(auto([]))) { say([sheetParts([])]);
 }
return null;
 }
if (jsT(sheetKey)) { (sheetKey = '');
hush([]);
 }
if (jsT(jsInvoke($(['view']), 'querySelector', ['#mfield, #tclock, .mcard']))) { (lastScreen = 'game');
return handleGame([$(['view'])]);
 }
(G = null);
q = jsAnd(jsInvoke($(['view']), 'querySelector', ['.fb']), () => question([$(['view'])]));
if (jsT(q)) { dynamic came, zero, m, name, boss;
came = !jsEq(lastScreen, 'task');
(lastScreen = 'task');
zero = jsInvoke(jsRe('^0\\/', ''), 'test', [jsOr(jsGet(jsOr(jsInvoke($(['view']), 'querySelector', ['[role=progressbar] + b']), () => <String, dynamic>{}), 'textContent'), () => '')]); m = jsInvoke(<dynamic>[...jsIter(jsInvoke($(['view']), 'querySelectorAll', ['p.small']))], 'find', [((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return jsInvoke(jsRe('^Uppdrag \\d', ''), 'test', [jsGet(p, 'textContent')]); })]); name = jsAnd(m, () => jsGet(jsInvoke(jsInvoke(jsGet(m, 'textContent'), 'replace', [jsRe('^Uppdrag \\d+ · ', ''), '']), 'split', [' · ']), 0)); boss = jsAnd(name, () => jsInvoke(name, 'match', [jsRe('^Boss: (.+)\$', '')]));
return handleQuestion([q, $(['view']), jsOr(jsAnd(name, () => (jsT(boss) ? jsAnd(came, () => jsInvoke(S, 'boss', [jsInvoke(StarLinesSV, 'name', [jsGet(boss, 1)])])) : jsAnd(zero, () => jsAdd(jsInvoke(StarLinesSV, 'name', [name]), '.')))), () => null)]);
 }
if ((!jsEq(jsGet(Q, 'key'), null) && !jsT(jsGet(Q, 'done')))) { hush([]);
 }
(Q = <String, dynamic>{'key': null, 'wrong': 0, 'done': false});
s = screenLines([]);
if (jsEq(jsGet(s, 'id'), 'galaxy')) { flySoon([]);
 }
if (jsEq(jsGet(s, 'id'), lastScreen)) { return null;
 }
was = lastScreen;
(lastScreen = jsGet(s, 'id'));
if (jsEq(jsGet(s, 'id'), 'result')) { sfx(['win']);
 }
if (((jsT(jsInvoke(jsGet(s, 'id'), 'startsWith', ['ob'])) && jsGt(jsGet(jsGet(s, 'id'), 'length'), 3)) && jsT(was))) { sfx(['star']);
 }
if ((jsT(auto([])) && jsT(jsGet(jsGet(s, 'auto'), 'length')))) { say([jsGet(s, 'auto')]);
 } else if (!jsEq(jsGet(s, 'id'), 'galaxy')) { hush([]);
 }
 return null; }

dynamic flyT = 0;

dynamic flySoon(List<dynamic> a$) { if (jsT(flown)) { return null;
 }
jsCall(jsHost('clearTimeout'), [flyT]);
(flyT = jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { if ((((jsT(flown) || !jsT($(['vp']))) || jsT(jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']))) || jsT(talking([])))) { return null;
 }
(flown = true);
if (jsT(auto([]))) { say([jsGet(S, 'fly'), jsAnd(nearName([]), () => jsInvoke(S, 'land', [nearName([])]))]);
 }
 return null; }), 1300]));
 return null; }

dynamic timer = 0;

dynamic later(List<dynamic> a$) { jsCall(jsHost('clearTimeout'), [timer]);
(timer = jsCall(jsHost('setTimeout'), [look, 40]));
 return null; }

dynamic seen = jsHostNew('MutationObserver', [later]);

dynamic toastEl = null;

dynamic landEl = null;

dynamic near = '';

dynamic radar = '';

dynamic radarTick(List<dynamic> a$) { dynamic e, t, was, k;
e = $(['radarT']); t = (jsT(e) ? jsGet(e, 'textContent') : '');
if (jsEq(t, radar)) { return null;
 }
was = radar;
(radar = t);
if (((!jsT(t) || !jsT(was)) || jsT(jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on'])))) { return null;
 }
k = jsInvoke(<dynamic>['Iskallt', 'Kallt', 'Ljummet', 'Varmt', 'Jättevarmt!'], 'indexOf', [t]);
if (((jsT(jsGet(O, 'sfx')) && !jsT(jsGet(O, 'mute'))) && jsT(started))) { jsInvoke(jsHost('StarApp'), 'effect', [jsAdd('radar', k)]);
 }
if ((jsT(auto([])) && !jsT(talking([])))) { say([tr([t])]);
 }
 return null; }

dynamic toastSeen = jsHostNew('MutationObserver', [((List<dynamic> a$) { dynamic t;
t = jsGet(toastEl, 'textContent');
if (!jsT(t)) { return null;
 }
sfx([(jsT(jsInvoke(jsRe('^Ingen robot', ''), 'test', [t])) ? 'hint' : (jsT(jsInvoke(jsRe('^Du hittade', ''), 'test', [t])) ? 'found' : (jsT(jsInvoke(jsRe('^Skannern', ''), 'test', [t])) ? 'scan' : (jsT(jsInvoke(jsRe('stänger vägen', ''), 'test', [t])) ? 'blocked' : (jsT(jsInvoke(jsRe('bränsle', ''), 'test', [t])) ? 'fuel' : (jsT(jsInvoke(jsRe('på nivå', ''), 'test', [t])) ? 'rankup' : 'open'))))))]);
if (((jsT(auto([])) && !jsT(jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on']))) && (!jsT(asking([])) || jsT(jsInvoke(jsRe('^Nästan!', ''), 'test', [t]))))) { say([tr([t])]);
 }
 return null; })]);

dynamic landSeen = jsHostNew('MutationObserver', [((List<dynamic> a$) { dynamic n;
n = nearName([]);
if (jsEq(n, near)) { return null;
 }
(near = n);
if (jsT(n)) { sfx(['hint']);
if ((jsT(auto([])) && !jsT(jsInvoke(jsGet($(['sheet']), 'classList'), 'contains', ['on'])))) { jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { if ((jsEq(nearName([]), n) && !jsT(talking([])))) { say([jsInvoke(S, 'land', [n])]);
 }
 return null; }), 700]);
 }
 }
 return null; })]);

dynamic phoneSeen = jsHostNew('MutationObserver', [((List<dynamic> a$) { dynamic ms; ms = jsArg(a$, 0);return jsInvoke(ms, 'forEach', [((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);jsInvoke(jsGet(m, 'addedNodes'), 'forEach', [((List<dynamic> a$) { dynamic n; n = jsArg(a$, 0);if ((jsT(jsGet(n, 'classList')) && jsT(jsInvoke(jsGet(n, 'classList'), 'contains', ['bigstar'])))) { jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { return sfx(['star']); }), 180]);
 }
 return null; })]);
jsInvoke(jsGet(m, 'removedNodes'), 'forEach', [((List<dynamic> a$) { dynamic n; n = jsArg(a$, 0);if ((jsT(jsGet(n, 'classList')) && jsT(jsInvoke(jsGet(n, 'classList'), 'contains', ['bigstar'])))) { sfx(['starland']);
 }
 return null; })]);
 return null; })]); })]);

dynamic travelSeen = jsHostNew('MutationObserver', [((List<dynamic> a$) { dynamic m;
m = jsInvoke(jsGet($(['travel']), 'className'), 'match', [jsRe('m-(\\w+)', '')]);
if (jsT(m)) { hush([]);
sfx([(jsT(jsGet(SFX, jsGet(m, 1))) ? jsGet(m, 1) : 'warp')]);
if (jsEq(jsGet(m, 1), 'whale')) { sfx(['whale']);
 }
 }
 return null; })]);

dynamic readText(List<dynamic> a$) { dynamic t; t = jsArg(a$, 0);dynamic e, s;
if (((!jsT(jsGet(t, 'closest')) || !jsT(jsInvoke(t, 'closest', ['#view, #sheetIn']))) || jsT(jsInvoke(t, 'closest', ['#vp, [data-nospeak], .lite, label, input, select, form, .soundBox'])))) { return null;
 }
if (jsT(jsInvoke(t, 'closest', ['.eq']))) { return readAll([]);
 }
e = jsOr(jsInvoke(t, 'closest', ['.stat3 > div, p, h1, h2, li']), () => jsInvoke(t, 'closest', ['b, span']));
if ((!jsT(e) || !jsT(jsInvoke(jsGet(e, 'textContent'), 'trim', [])))) { return null;
 }
s = text([e]);
if (jsT(s)) { say([<String, dynamic>{'t': s, 'el': e}]);
 }
 return null; }

dynamic hold = 0;

dynamic held = false;

dynamic API = <String, dynamic>{'say': say, 'hush': hush, 'sfx': sfx, 'readAll': readAll, 'options': O, 'device': <dynamic>[], 'log': <dynamic>[], 'mute': mute, 'loud': loud};

/// The look of the speaker buttons.
const voiceCss = r'''
.muteBtn{width:44px;height:44px;flex:none;border-radius:50%;border:2px solid #6C76B8;background:#1B2457;color:#F5F3FF;display:flex;align-items:center;justify-content:center;padding:0;cursor:pointer}
.muteBtn.off{background:#FF5A6E;border-color:#FF5A6E;color:#0B0F26}.muteBtn:focus-visible{outline:3px solid #fff}#phone>.muteBtn{position:absolute;z-index:65;top:14px;right:14px;display:none}#phone:has(#sheet.on)>.muteBtn{display:flex}#phone:has(#go)>.muteBtn{display:none}
.readOff .sayBtn{display:none}
.sayBtn{position:absolute;z-index:45;right:14px;top:78px;width:48px;height:48px;border-radius:50%;background:#3DDCFF;color:#0B0F26;display:flex;align-items:center;justify-content:center;border:3px solid #0B0F26;box-shadow:0 3px 0 #0B0F26;cursor:pointer}
.sayBtn.on{animation:sayP .9s ease-in-out infinite}@keyframes sayP{50%{transform:scale(1.12)}}.sayNow{outline:4px solid #3DDCFF;outline-offset:2px}.sayBtn:focus-visible{outline:3px solid #fff}
#sheet .in{position:relative}.sayBtn[hidden]{display:none}
.soundBox .set{display:flex;justify-content:space-between;align-items:center;gap:10px}.soundBox label{font-weight:800}.soundBox input[type=checkbox]{width:28px;height:28px;accent-color:#39D98A}
#go{position:absolute;inset:0;z-index:60;background:rgba(14,20,51,.96);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:26px;color:#F5F3FF}#go button{width:132px;height:132px;border-radius:50%;background:#FFC93C;border:0;box-shadow:0 8px 0 #B8860B;cursor:pointer;display:flex;align-items:center;justify-content:center;animation:sayP 1.6s ease-in-out infinite}
@media (prefers-reduced-motion:reduce){.sayBtn.on,#go button{animation:none}}''';

/// Starts to listen to the page. Call it when the page is there.
void voiceInit() {
started = false;
jsInvoke(jsHost('document'), 'addEventListener', ['pointerdown', ((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);dynamic b;
b = jsAnd(jsGet(jsGet(e, 'target'), 'closest'), () => jsInvoke(jsGet(e, 'target'), 'closest', ['#phone button']));
(held = false);
jsCall(jsHost('clearTimeout'), [hold]);
if (((!jsT(b) || jsT(jsInvoke(jsRe('sayBtn|muteBtn', ''), 'test', [jsGet(b, 'className')]))) || jsT(jsInvoke(b, 'closest', ['#go'])))) { return null;
 }
(hold = jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { dynamic t;
t = label([b]);
if (jsT(t)) { (held = true);
say([t]);
 }
 return null; }), 600]));
 return null; }), true]);
jsInvoke(<dynamic>['pointerup', 'pointercancel'], 'forEach', [((List<dynamic> a$) { dynamic k; k = jsArg(a$, 0);return jsInvoke(jsHost('document'), 'addEventListener', [k, ((List<dynamic> a$) { return jsCall(jsHost('clearTimeout'), [hold]); }), true]); })]);
jsInvoke(jsHost('document'), 'addEventListener', ['click', ((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);dynamic b;
b = jsAnd(jsGet(jsGet(e, 'target'), 'closest'), () => jsInvoke(jsGet(e, 'target'), 'closest', ['button']));
if ((((!jsT(b) && !jsT(held)) && !jsT(jsGet(O, 'mute'))) && jsT(started))) { readText([jsGet(e, 'target')]);
 }
if (jsT(held)) { (held = false);
jsInvoke(e, 'preventDefault', []);
jsInvoke(e, 'stopImmediatePropagation', []);
return null;
 }
if (!jsT(b)) { return null;
 }
if (jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['muteBtn']))) { jsInvoke(e, 'stopImmediatePropagation', []);
start([]);
return mute([!jsT(jsGet(O, 'mute'))]);
 }
if (jsT(jsInvoke(jsGet(b, 'classList'), 'contains', ['sayBtn']))) { jsInvoke(e, 'stopImmediatePropagation', []);
start([]);
return readAll([]);
 }
if (jsEq(jsGet(b, 'id'), 'snTest')) { jsInvoke(e, 'stopImmediatePropagation', []);
start([]);
return (jsT(jsGet(O, 'mute')) ? readAll([]) : ((jsT(voice([])) || jsT(clip(['Ja!']))) ? say([jsGet(S, 'test')]) : note(['Den här enheten har ingen svensk röst.'])));
 }
start([]);
if (jsT(jsGet(b, 'disabled'))) { return null;
 }
if (jsT(jsGet(jsGet(b, 'dataset'), 'lvl'))) { dynamic t;
t = jsAdd(tr([jsInvoke(b, 'querySelector', ['b'])]), '!');
jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { return say2([t]); }), 250]);
 }
if (!jsT(jsInvoke(jsRe('^(ans)', ''), 'test', [jsGet(b, 'className')]))) { sfx(['tap']);
 }
if (!jsEq(jsGet(jsGet(b, 'dataset'), 'lock'), null)) { jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { if (jsT(jsInvoke(jsHost('document'), 'querySelector', ['[data-lock].ok']))) { jsCall(jsHost('setTimeout'), [((List<dynamic> a$) { return sfx(['land']); }), 700]);
 }
 return null; }), 60]);
 }
 return null; }), true]);
jsInvoke(jsHost('document'), 'addEventListener', ['change', ((List<dynamic> a$) { dynamic e; e = jsArg(a$, 0);dynamic t, k;
t = jsGet(e, 'target');
if (jsEq(jsGet(t, 'id'), 'snAll')) { return mute([!jsT(jsGet(t, 'checked'))]);
 }
k = jsGet(<String, dynamic>{'snRead': 'read', 'snFx': 'sfx', 'snMu': 'music', 'snVo': 'voice'}, jsGet(t, 'id'));
if (!jsT(k)) { return null;
 }
(jsSet(O, k, (jsEq(jsGet(t, 'type'), 'checkbox') ? jsGet(t, 'checked') : jsGet(t, 'value'))));
store([]);
if (jsEq(k, 'read')) { hush([]);
showMute([]);
 }
musicTick([]);
 return null; })]);
jsInvoke(jsHost('document'), 'addEventListener', ['visibilitychange', ((List<dynamic> a$) { if (jsT(jsGet(jsHost('document'), 'hidden'))) { hush([]);
 }
 return null; })]);
muteBtn([$(['phone'])]);
jsInvoke(seen, 'observe', [$(['view']), <String, dynamic>{'childList': true}]);
jsInvoke(seen, 'observe', [$(['sheetIn']), <String, dynamic>{'childList': true}]);
jsInvoke(seen, 'observe', [$(['sheet']), <String, dynamic>{'attributes': true, 'attributeFilter': <dynamic>['class']}]);
jsInvoke(phoneSeen, 'observe', [$(['phone']), <String, dynamic>{'childList': true}]);
jsInvoke(travelSeen, 'observe', [$(['travel']), <String, dynamic>{'attributes': true, 'attributeFilter': <dynamic>['class']}]);
jsCall(jsHost('setInterval'), [((List<dynamic> a$) { dynamic t, l;
radarTick([]);
gameTick([]);
t = $(['toast']); l = $(['landBtn']);
if (!jsEq(t, toastEl)) { jsInvoke(toastSeen, 'disconnect', []);
(toastEl = t);
if (jsT(t)) { jsInvoke(toastSeen, 'observe', [t, <String, dynamic>{'childList': true}]);
 }
 }
if (!jsEq(l, landEl)) { jsInvoke(landSeen, 'disconnect', []);
(landEl = l);
(near = '');
if (jsT(l)) { jsInvoke(landSeen, 'observe', [l, <String, dynamic>{'attributes': true, 'attributeFilter': <dynamic>['style'], 'childList': true}]);
 }
 }
 return null; }), 200]);
start([]);
look([]);
}
