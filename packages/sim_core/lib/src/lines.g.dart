// GENERATED from the simulation's audio/ by tool/sim_port/audio.mjs. Do not edit.
// ignore_for_file: type=lint
// dart format off
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_label, unused_element

import 'js.dart';

dynamic RULES = <dynamic>[<dynamic>[jsRe('^Öppna dockan på (.+)\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return 'Vi ska landa på ${jsStr(jsGet(m, 1))}! Svara rätt så öppnas dörren.'; })], <dynamic>[jsRe(' öppnar bara dockan för piloter som ', ''), ((List<dynamic> a$) { return ''; })], <dynamic>[jsRe('^Dockan är öppen!', ''), ((List<dynamic> a$) { return 'Rätt! Nu landar vi.'; })], <dynamic>[jsRe('^Rätt! \\+1 stjärna\$', ''), ((List<dynamic> a$) { return 'Rätt! Du fick en stjärna.'; })], <dynamic>[jsRe('^Rätt! \\+(\\d+) (röda )?stjärn(a|or)\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return 'Rätt! Du fick ${jsStr((jsEq(jsGet(m, 1), '1') ? 'en' : jsGet(m, 1)))} ${jsStr(jsOr(jsGet(m, 2), () => ''))}stjärn${jsStr(jsGet(m, 3))}.'; })], <dynamic>[jsRe('^(Snälla|Lagom kluriga|Svåra) tal\\. (\\d) stjärn(a|or) för varje rätt svar\\.\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return '${jsStr(jsGet(m, 1))} tal. ${jsStr((jsEq(jsGet(m, 2), '1') ? 'En' : jsGet(m, 2)))} stjärn${jsStr(jsGet(m, 3))} för varje rätt svar.'; })], <dynamic>[jsRe('^(Lätt|Medel|Svår): (\\d) stjärn(a|or) per rätt svar\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return '${jsStr(jsGet(m, 1))}. ${jsStr((jsEq(jsGet(m, 2), '1') ? 'En' : jsGet(m, 2)))} stjärn${jsStr(jsGet(m, 3))} för varje rätt svar.'; })], <dynamic>[jsRe('^1 stjärna per rätt svar\$', ''), ((List<dynamic> a$) { return 'En stjärna per rätt svar'; })], <dynamic>[jsRe('^Du hittade alla (\\d) par med .* och fick (\\d+) stjärn(a|or)\\.\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return 'Du hittade alla ${jsStr(jsGet(m, 1))} par och fick ${jsStr((jsEq(jsGet(m, 2), '1') ? 'en' : jsGet(m, 2)))} stjärn${jsStr(jsGet(m, 3))}.'; })], <dynamic>[jsRe('^(Du tog \\d av \\d meteorer på första försöket och fick) 1 stjärna\\.\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return jsAdd(jsGet(m, 1), ' en stjärna.'); })], <dynamic>[jsRe('^(Tornet blev \\d+ block högt\\. Du fick) 1 stjärna\\.\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return jsAdd(jsGet(m, 1), ' en stjärna.'); })], <dynamic>[jsRe('^Luma: ”(.+)”\$', ''), ((List<dynamic> a$) { dynamic m; m = jsArg(a$, 0);return jsGet(m, 1); })], <dynamic>[jsRe('^SUPERSKOTT!\$', ''), ((List<dynamic> a$) { return 'Superskott!'; })], <dynamic>[jsRe('^Där satt den! Ingen stjärna', ''), ((List<dynamic> a$) { return 'Där satt den! Bra kämpat.'; })], <dynamic>[jsRe('^\\+1 bränsle!\$', ''), ((List<dynamic> a$) { return 'Ett bränsle till!'; })], <dynamic>[jsRe('^OK\$', ''), ((List<dynamic> a$) { return 'Okej'; })], <dynamic>[jsRe('^[?\\s]+\$', ''), ((List<dynamic> a$) { return ''; })], <dynamic>[jsRe('^Välkommen hem, pilot .*!\$', ''), ((List<dynamic> a$) { return 'Välkommen hem, pilot!'; })], <dynamic>[jsRe('^Pilot .+\$', ''), ((List<dynamic> a$) { return 'Pilot'; })], <dynamic>[jsRe('^Din planet (?!finns på kartan!\$).+\$', ''), ((List<dynamic> a$) { return 'Din egen planet'; })]];

dynamic PART = <String, dynamic>{'2': <dynamic>['halv', 'halvor'], '3': <dynamic>['tredjedel', 'tredjedelar'], '4': <dynamic>['fjärdedel', 'fjärdedelar'], '5': <dynamic>['femtedel', 'femtedelar'], '6': <dynamic>['sjättedel', 'sjättedelar'], '7': <dynamic>['sjundedel', 'sjundedelar'], '8': <dynamic>['åttondel', 'åttondelar'], '9': <dynamic>['niondel', 'niondelar'], '10': <dynamic>['tiondel', 'tiondelar'], '12': <dynamic>['tolftedel', 'tolftedelar'], '15': <dynamic>['femtondel', 'femtondelar'], '16': <dynamic>['sextondel', 'sextondelar'], '20': <dynamic>['tjugondel', 'tjugondelar'], '100': <dynamic>['hundradel', 'hundradelar']};

dynamic frac(List<dynamic> a$) { dynamic n, d; n = jsArg(a$, 0);d = jsArg(a$, 1);return (jsT(jsGet(PART, d)) ? '${jsStr((jsEq(jsNum(n), 1) ? 'en' : n))} ${jsStr(jsGet(jsGet(PART, d), (jsEq(jsNum(n), 1) ? 0 : 1)))}' : '${jsStr(n)} genom ${jsStr(d)}'); }

dynamic words(List<dynamic> a$) { dynamic s; s = jsArg(a$, 0);return jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsInvoke(jsStringFn([s]), 'replace', [jsRe('<sup>\\s*\\?\\s*<\\/sup>', 'g'), ' upphöjt till vad']), 'replace', [jsRe('<sup>(.*?)<\\/sup>', 'g'), ' upphöjt till \$1 ']), 'replace', [jsRe('<br\\s*\\/?>', 'g'), ', ']), 'replace', [jsRe('<[^>]*>', 'g'), '']), 'replace', [jsRe('[”“"]', 'g'), '']), 'replace', [jsRe('Kraft: (?=Sköld|Ledsagare|Halvering|Dubbel kraft|Byte)', 'g'), 'Kraften heter ']), 'replace', [jsRe('(Sköld|Ledsagare|Halvering|Dubbel kraft|Byte): ', 'g'), '\$1. ']), 'replace', [jsRe('röda !(?= )', 'g'), 'röda utropstecknet']), 'replace', [jsRe('ett !(?= )', 'g'), 'ett utropstecken']), 'replace', [jsRe(': \\+(\\d+) ', 'g'), ': \$1 ']), 'replace', [jsRe('★ (\\d+) (guld|röda)\\b', 'g'), ((List<dynamic> a$) { dynamic u_, n, k; u_ = jsArg(a$, 0);n = jsArg(a$, 1);k = jsArg(a$, 2);return '${jsStr(n)} ${jsStr((jsEq(k, 'guld') ? 'guldstjärnor' : 'röda stjärnor'))}'; })]), 'replace', [jsRe('★ (\\d+)', 'g'), '\$1 stjärnor']), 'replace', [jsRe('(\\d) ★', 'g'), '\$1 stjärnor']), 'replace', [jsRe('[★△]', 'g'), '']), 'replace', [jsRe('cm²', 'g'), 'kvadratcentimeter']), 'replace', [jsRe('([\\dx])²', 'g'), '\$1 i kvadrat']), 'replace', [jsRe('([\\dx])³', 'g'), '\$1 upphöjt till 3']), 'replace', [jsRe('\\b1 000\\b', 'g'), '1000']), 'replace', [jsRe('√(\\d+)', 'g'), 'roten ur \$1']), 'replace', [jsRe('½', 'g'), 'hälften']), 'replace', [jsRe('Räkna med π ≈ ', 'g'), 'Räkna med att pi är ungefär ']), 'replace', [jsRe('π', 'g'), 'pi']), 'replace', [jsRe('\\?\\/(\\d+)', 'g'), ((List<dynamic> a$) { dynamic u_, d; u_ = jsArg(a$, 0);d = jsArg(a$, 1);return 'hur många ${jsStr((jsT(jsGet(PART, d)) ? jsGet(jsGet(PART, d), 1) : jsAdd('delar av ', d)))}'; })]), 'replace', [jsRe('x\\/(\\d+)', 'g'), 'x delat med \$1']), 'replace', [jsRe('(^|[^\\d])1\\/2 av en\\b', 'g'), '\$1halva av en']), 'replace', [jsRe('(\\d+)\\/(\\d+)', 'g'), ((List<dynamic> a$) { dynamic u_, a, b; u_ = jsArg(a$, 0);a = jsArg(a$, 1);b = jsArg(a$, 2);return frac([a, b]); })]), 'replace', [jsRe('(\\d+)\\.(\\d+)', 'g'), '\$1,\$2']), 'replace', [jsRe('(\\d)\\s*%', 'g'), '\$1 procent']), 'replace', [jsRe('%', 'g'), 'procent']), 'replace', [jsRe('(^|[^\\d,])1°', 'g'), ((List<dynamic> a$) { dynamic u_, a; u_ = jsArg(a$, 0);a = jsArg(a$, 1);return jsAdd(a, '1 grad'); })]), 'replace', [jsRe('(\\d)°', 'g'), '\$1 grader']), 'replace', [jsRe('(^|[^\\d\\s,]\\s*)1 kr\\b', 'g'), '\$11 krona']), 'replace', [jsRe('(\\d) kr\\b', 'g'), '\$1 kronor']), 'replace', [jsRe('(\\d) cm\\b', 'g'), '\$1 centimeter']), 'replace', [jsRe('(\\d) min\\b', 'g'), '\$1 minuter']), 'replace', [jsRe('\\br = ', 'g'), 'radien är ']), 'replace', [jsRe('(\\d)x\\b', 'g'), '\$1 x']), 'replace', [jsRe('(\\d|x)\\((?=x)', 'g'), '\$1 gånger (']), 'replace', [jsRe('\\((−\\d+)\\)', 'g'), '\$1']), 'replace', [jsRe('\\((x [+−] \\d+)\\)', 'g'), ' parentes \$1 slut parentes ']), 'replace', [jsRe('^\\(([^()]*)\\)(?= upphöjt)', ''), ' parentes \$1 slut parentes ']), 'replace', [jsRe('\\s*\\(([^()]*)\\)(?=[.,!?])', 'g'), ', \$1']), 'replace', [jsRe('\\s*\\(([^()]*)\\)', 'g'), ', \$1,']), 'replace', [jsRe('(\\d)\\s*·\\s*(?=\\d)', 'g'), '\$1 gånger ']), 'replace', [jsRe('\\s+·\\s+', 'g'), '. ']), 'replace', [jsRe('\\s*\\+\\s*', 'g'), ' plus ']), 'replace', [jsRe('\\s*×\\s*', 'g'), ' gånger ']), 'replace', [jsRe('\\s*÷\\s*', 'g'), ' delat med ']), 'replace', [jsRe('−|(^|\\s)-(?=\\d)', 'g'), ' minus ']), 'replace', [jsRe('\\s*≈\\s*', 'g'), ' är ungefär ']), 'replace', [jsRe('\\s*=\\s*', 'g'), ' är lika med ']), 'replace', [jsRe(' ?…', 'g'), '…']), 'replace', [jsRe('\\s+', 'g'), ' ']), 'replace', [jsRe(' ([,.?!…])', 'g'), '\$1']), 'trim', []), 'replace', [jsRe(',\$', ''), '']);
 return null; }

dynamic equation(List<dynamic> a$) { dynamic html; html = jsArg(a$, 0);dynamic t, m;
t = jsInvoke(jsInvoke(jsInvoke(jsStringFn([html]), 'replace', [jsRe('<(?!\\/?sup|br)[^>]*>', 'g'), '']), 'replace', [jsRe('\\s+', 'g'), ' ']), 'trim', []);
m = null;
if (jsT(jsInvoke(jsRe('^Hörn på en triangel', ''), 'test', [t]))) { return 'Hur många hörn har en triangel?';
 }
if ((jsT((m = jsInvoke(t, 'match', [jsRe('^(.+?) ([+−×÷]) \\? = ([−\\d ,.]+)\$', '')]))) || jsT((m = jsInvoke(t, 'match', [jsRe('^(.+?) (\\+) \\? = (\\d+)', '')]))))) { return '${jsStr(words([jsGet(m, 1)]))} ${jsStr(jsGet(<String, dynamic>{'+': 'plus', '−': 'minus', '×': 'gånger', '÷': 'delat med'}, jsGet(m, 2)))} vad är ${jsStr(words([jsGet(m, 3)]))}?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^(.*?)<br>x = \\?\$', '')])))) { return '${jsStr(words([jsGet(m, 1)]))}. Vad är x?';
 }
if (jsT(jsInvoke(jsRe('^Area [=≈] \\? ', ''), 'test', [t]))) { return (jsT(jsInvoke(jsRe('rutor', ''), 'test', [t])) ? 'Hur många rutor är arean?' : 'Hur stor är arean?');
 }
if (jsT(jsInvoke(jsRe('^Omkrets', ''), 'test', [t]))) { return 'Hur lång är omkretsen?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^½ av (\\d+)', '')])))) { return 'Vad är hälften av ${jsStr(jsGet(m, 1))}?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^1\\/(\\d+) av (\\d+)', '')])))) { return 'Vad är ${jsStr((jsEq(jsGet(m, 1), '2') ? 'hälften' : frac([1, jsGet(m, 1)])))} av ${jsStr(jsGet(m, 2))}?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^(\\d+) → \\D*(10|100)(-tal)?\$', '')])))) { return 'Vad blir ${jsStr(jsGet(m, 1))}?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^(\\d+\\/\\d+) eller (\\d+\\/\\d+)\\?\$', '')])))) { return 'Vilket är störst, ${jsStr(words([jsGet(m, 1)]))} eller ${jsStr(words([jsGet(m, 2)]))}?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^(\\S+)\\s+(?:eller|or)\\s+(\\S+)\$', '')])))) { return '${jsStr(words([jsGet(m, 1)]))} eller ${jsStr(words([jsGet(m, 2)]))}?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^(\\d+) kr, (\\d+) ?% (?:rabatt|off)\$', '')])))) { return '${jsStr(jsGet(m, 1))} kronor, ${jsStr(jsGet(m, 2))} procent rabatt.';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^([−\\d, ]+), \\?\$', '')])))) { return '${jsStr(words([jsGet(m, 1)]))}, och sedan?';
 }
if (jsT((m = jsInvoke(t, 'match', [jsRe('^(.*?) = \\?\$', '')])))) { dynamic w;
w = words([jsGet(m, 1)]);
return 'Vad är ${jsStr(jsAdd(jsInvoke(jsGet(w, 0), 'toLowerCase', []), jsInvoke(w, 'slice', [1])))}?';
 }
return jsInvoke(words([t]), 'replace', [jsRe('[.?!]?\$', ''), (jsT(jsInvoke(jsRe('\\?|vad\$|hur många', ''), 'test', [words([t])])) ? '?' : '.')]);
 return null; }

dynamic tr(List<dynamic> a$) { dynamic text; text = jsArg(a$, 0);dynamic t;
t = jsInvoke(jsInvoke(jsInvoke(jsStringFn([jsOr(text, () => '')]), 'replace', [jsRe('\\p{Extended_Pictographic}', 'gu'), '']), 'replace', [jsRe('\\s+', 'g'), ' ']), 'trim', []);
if (!jsT(t)) { return '';
 }
for (final dynamic e1$ in jsIter(RULES)) { dynamic re, fn; final d2$ = jsIter(e1$);re = jsArg(d2$, 0); fn = jsArg(d2$, 1); { dynamic m;
m = jsInvoke(t, 'match', [re]);
if (jsT(m)) { return jsCall(fn, [m]);
 }
 } }
return jsInvoke(words([t]), 'replace', [jsRe(' är lika med ', 'g'), ' är ']);
 return null; }

dynamic SCREEN = <String, dynamic>{'hello': 'Hej! Jag heter Orbi, och jag är din robotkompis.', 'colour': 'Vilken färg ska ditt rymdskepp ha? Tryck på det du tycker bäst om.', 'colourDone': 'Tryck på den gula knappen när du är klar.', 'age': 'Hur gammal är du? Tryck på din ålder.', 'ageDone': 'Tryck på den gula knappen, så börjar äventyret!', 'fly': 'Dra med fingret för att flyga. Leta efter planeter!', 'galaxy': 'Du är ute i rymden. Dra med fingret för att flyga. Flyg till en planet för att räkna och samla stjärnor. Håll fingret på en knapp, så berättar jag vad den gör.', 'land': ((List<dynamic> a$) { dynamic p; p = jsArg(a$, 0);return 'Här är ${jsStr(p)}! Tryck på den gula knappen för att landa.'; }), 'start': 'Tryck på den gula knappen för att börja.', 'hangar': 'Det här är hangaren. Här kan du byta färg och utseende på ditt skepp.', 'shop': 'Välkommen till stjärnbutiken! Här kan du köpa saker för stjärnorna du har samlat.', 'crew': 'Här är du och alla vänner som du har räddat.', 'boss': ((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return 'Nu möter du ${jsStr(b)}! Varje rätt svar tar ett hjärta.'; }), 'praise': <dynamic>['Rätt!', 'Superbra!', 'Mitt i prick!', 'Stjärnklart!', 'Ja!'], 'got': 'Där satt den! Bra kämpat.', 'no': 'Inte riktigt. Här kommer en ledtråd.', 'hint': 'Här är en ledtråd.', 'done': ((List<dynamic> a$) { dynamic s; s = jsArg(a$, 0);return 'Uppdraget är klart! Du fick ${jsStr(s)} av 3 stjärnor.'; }), 'bossDone': ((List<dynamic> a$) { dynamic b; b = jsArg(a$, 0);return 'Du besegrade ${jsStr(b)}!'; }), 'or': 'eller', 'test': 'Hej! Jag heter Orbi. Vad är 3 plus 4?'};

dynamic StarLinesSV = <String, dynamic>{'RULES': RULES, 'SCREEN': SCREEN, 'tr': tr, 'words': words, 'equation': equation, 'name': ((List<dynamic> a$) { dynamic t; t = jsArg(a$, 0);return t; })};

void linesInit() {

}
