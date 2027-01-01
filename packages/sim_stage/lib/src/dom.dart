/// A small tree of elements with the parts of the browser's DOM that the
/// simulation's script uses.
library;

import 'package:sim_core/js.dart' show JsHost, jsCall, jsNum, jsStr, jsT;

import 'anim.dart';
import 'canvas.dart';
import 'css.dart';
import 'layout.dart';
import 'stage.dart';

abstract class Nd {
  El? parent;
}

class Tx extends Nd with JsHost {
  Tx(this.data);
  String data;
  @override
  dynamic get(String k) => switch (k) {
    'textContent' || 'data' || 'nodeValue' => data,
    'nodeType' => 3,
    'parentNode' || 'parentElement' => parent,
    _ => null,
  };
  @override
  void set(String k, dynamic v) {
    data = jsStr(v);
    final p = parent;
    if (p != null) p.stage?.textChanged(p);
  }

  @override
  dynamic call(String name, List<dynamic> a) {
    if (name != 'remove') throw UnsupportedError('A text has no $name');
    final p = parent;
    if (p == null) return null;
    p.nodes.remove(this);
    parent = null;
    p.stage?.treeChanged(p);
    return null;
  }
}

const voidTags = {'img', 'br', 'input', 'hr', 'meta', 'link'};

String _entity(String s) => s.contains('&')
    ? s.replaceAllMapped(RegExp(r'&(#x?[0-9a-fA-F]+|[a-zA-Z]+);'), (m) {
        final n = m[1]!;
        if (n.startsWith('#x')) {
          return String.fromCharCode(int.parse(n.substring(2), radix: 16));
        }
        if (n.startsWith('#')) {
          return String.fromCharCode(int.parse(n.substring(1)));
        }
        return const {
              'amp': '&',
              'lt': '<',
              'gt': '>',
              'quot': '"',
              'nbsp': '\u00a0',
              'times': '×',
              'shy': '\u00ad',
            }[n] ??
            m[0]!;
      })
    : s;

/// Reads HTML as the browser does, for the kind of HTML the simulation writes.
List<Nd> parseHtml(String s) {
  final root = El('#root'), stack = <El>[root];
  var i = 0;
  while (i < s.length) {
    final lt = s.indexOf('<', i);
    if (lt < 0 || lt + 1 >= s.length) {
      stack.last.addRaw(Tx(_entity(s.substring(i))));
      break;
    }
    final c = s.codeUnitAt(lt + 1);
    final isTag = c == 47 || c == 33 || (c | 32) >= 97 && (c | 32) <= 122;
    if (!isTag) {
      stack.last.addRaw(Tx(_entity(s.substring(i, lt + 1))));
      i = lt + 1;
      continue;
    }
    if (lt > i) stack.last.addRaw(Tx(_entity(s.substring(i, lt))));
    if (c == 33) {
      final e = s.indexOf('-->', lt);
      i = e < 0 ? s.length : e + 3;
      continue;
    }
    if (c == 47) {
      final gt = s.indexOf('>', lt),
          name = s.substring(lt + 2, gt).trim().toLowerCase();
      for (var k = stack.length - 1; k > 0; k--) {
        if (stack[k].tag == name) {
          stack.length = k;
          break;
        }
      }
      i = gt + 1;
      continue;
    }
    // an opening tag with its attributes
    var p = lt + 1;
    while (p < s.length && !' \n\t>/'.contains(s[p])) {
      p++;
    }
    final raw = s.substring(lt + 1, p), el = El(raw.toLowerCase());
    var selfClose = false;
    while (p < s.length && s[p] != '>') {
      if (' \n\t'.contains(s[p])) {
        p++;
        continue;
      }
      if (s[p] == '/') {
        selfClose = p + 1 < s.length && s[p + 1] == '>';
        p++;
        continue;
      }
      final a = p;
      while (p < s.length &&
          !' \n\t=>'.contains(s[p]) &&
          !(s[p] == '/' && p + 1 < s.length && s[p + 1] == '>')) {
        p++;
      }
      final k = s.substring(a, p).toLowerCase();
      var v = '';
      if (p < s.length && s[p] == '=') {
        p++;
        if (p < s.length && (s[p] == '"' || s[p] == "'")) {
          final e = s.indexOf(s[p], p + 1);
          v = s.substring(p + 1, e < 0 ? s.length : e);
          p = e < 0 ? s.length : e + 1;
        } else {
          final b = p;
          while (p < s.length && !' \n\t>'.contains(s[p])) {
            p++;
          }
          v = s.substring(b, p);
        }
      }
      if (k.isNotEmpty) el.attrs.putIfAbsent(k, () => _entity(v));
    }
    i = p + 1;
    // a paragraph ends when a new block starts
    if (stack.last.tag == 'p' &&
        const {
          'p',
          'div',
          'ul',
          'ol',
          'h1',
          'h2',
          'h3',
          'table',
        }.contains(el.tag)) {
      stack.removeLast();
    }
    if (const {'li', 'tr', 'option'}.contains(el.tag) &&
        stack.last.tag == el.tag) {
      stack.removeLast();
    }
    stack.last.addRaw(el);
    final svg = el.isSvg || stack.any((e) => e.tag == 'svg');
    if (!voidTags.contains(el.tag) &&
        !(selfClose && svg) &&
        !(selfClose && el.tag == 'svg')) {
      stack.add(el);
    }
  }
  final l = List<Nd>.of(root.nodes);
  for (final n in l) {
    n.parent = null;
  }
  return l;
}

String _esc(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

class El extends Nd with JsHost {
  El(this.tag);
  final String tag;
  final Map<String, String> attrs = {};
  final List<Nd> nodes = [];

  // ---- what the style and layout code keeps here
  CS? cs, csBefore, csAfter;
  Bx? box;

  /// The style right now, with what an animation changes.
  CS? live, liveBefore, liveAfter;
  bool boxStale = true;
  final Map<String, String> sig = {};
  Bx? boxBefore, boxAfter;
  double scrollTop = 0, scrollLeft = 0;
  final Map<String, dynamic> props = {};
  final List<(String, dynamic, bool)> listeners = [];
  List<Anim>? anims, animsBefore, animsAfter;
  Map<String, String>? _style;
  Set<String>? _classes;
  bool active = false;

  static const _svgTags = {
    'svg',
    'path',
    'circle',
    'rect',
    'g',
    'ellipse',
    'line',
    'polygon',
    'polyline',
    'text',
    'defs',
    'stop', //
    'lineargradient',
    'radialgradient',
    'image',
    'clippath',
    'filter',
    'fegaussianblur',
    'animatemotion',
    'tspan',
    'use',
  };
  bool get isSvg => _svgTags.contains(tag);
  String get id => attrs['id'] ?? '';
  Set<String> get classes => _classes ??= (attrs['class'] ?? '')
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .toSet();
  bool get disabled => attrs.containsKey('disabled');

  /// The element's own style="…". The last one set comes last.
  Map<String, String> get style =>
      _style ??= {for (final d in parseDecls(attrs['style'] ?? '')) d.$1: d.$2};
  String get styleText =>
      style.entries.map((e) => '${e.key}:${e.value}').join(';');

  Iterable<El> get els => nodes.whereType<El>();
  El get root {
    var e = this;
    while (e.parent != null) {
      e = e.parent!;
    }
    return e;
  }

  Stage? get stage {
    final r = root;
    return r is RootEl ? r.owner : null;
  }

  Iterable<El> get all sync* {
    for (final c in els) {
      yield c;
      yield* c.all;
    }
  }

  String get text => nodes
      .map(
        (n) => switch (n) {
          final Tx t => t.data,
          final El e => e.text,
          _ => '',
        },
      )
      .join();

  void addRaw(Nd n) {
    nodes.add(n);
    n.parent = this;
  }

  void _changed() => stage?.treeChanged(this);

  void setAttr(String k, String? v) {
    final old = attrs[k];
    if (old == v) return;
    if (v == null) {
      attrs.remove(k);
    } else {
      attrs[k] = v;
    }
    if (k == 'class') _classes = null;
    if (k == 'style') {
      _style = null;
      stage?.inlineChanged(this);
    } else if (!k.startsWith('aria-') && k != 'title') {
      stage?.attrChanged(this, k);
    }
  }

  void setStyle(String k, String v) {
    final s = style;
    if (v.isEmpty) {
      if (s.remove(k) == null) return;
    } else {
      if (s[k] == v) return;
      s.remove(k);
      s[k] = v;
    }
    stage?.inlineChanged(this);
  }

  void remove() {
    final p = parent;
    if (p == null) return;
    final st = stage;
    p.nodes.remove(this);
    parent = null;
    st?.gone(this);
    st?.treeChanged(p);
  }

  void insert(int at, Nd n) {
    if (n is El) n.remove();
    nodes.insert(at.clamp(0, nodes.length), n);
    n.parent = this;
    _changed();
  }

  void clear() {
    final st = stage;
    for (final c in nodes) {
      if (c is El) st?.gone(c);
      c.parent = null;
    }
    nodes.clear();
  }

  set innerHTML(String h) {
    clear();
    for (final n in parseHtml(h)) {
      addRaw(n);
    }
    _changed();
  }

  String get innerHTML => nodes
      .map(
        (n) => switch (n) {
          final Tx t => _esc(t.data),
          final El e => e.outerHTML,
          _ => '',
        },
      )
      .join();
  String get outerHTML {
    final a = [
      for (final e in attrs.entries)
        if (e.key != 'style')
          ' ${e.key}="${_esc(e.value).replaceAll('"', '&quot;')}"',
      if (style.isNotEmpty) ' style="${styleText.replaceAll('"', '&quot;')}"',
    ].join();
    return '<$tag$a>${voidTags.contains(tag) ? '' : '$innerHTML</$tag>'}';
  }

  El? closest(String sel) {
    final l = parseSelectors(sel);
    for (El? e = this; e != null; e = e.parent) {
      if (l.any((s) => s.matches(e!))) return e;
    }
    return null;
  }

  El? query(String sel) {
    final l = parseSelectors(sel);
    for (final e in all) {
      if (l.any((s) => s.matches(e, this))) return e;
    }
    return null;
  }

  List<dynamic> queryAll(String sel) {
    final l = parseSelectors(sel);
    return <dynamic>[
      for (final e in all)
        if (l.any((s) => s.matches(e, this))) e,
    ];
  }

  // ---- what the script sees
  Bx? _laid() {
    stage?.flush();
    return box;
  }

  static String kebab(String k) => k.startsWith('--')
      ? k
      : k.replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}');

  @override
  dynamic get(String k) {
    switch (k) {
      case 'style':
        return _StyleObj(this);
      case 'classList':
        return _ClassObj(this);
      case 'dataset':
        return _DataObj(this);
      case 'innerHTML':
        return innerHTML;
      case 'outerHTML':
        return outerHTML;
      case 'textContent':
      case 'innerText':
        return text;
      case 'firstElementChild':
        return els.firstOrNull;
      case 'lastElementChild':
        return els.lastOrNull;
      case 'firstChild':
        return nodes.firstOrNull;
      case 'children':
        return <dynamic>[...els];
      case 'nodeType':
        return 1;
      case 'childNodes':
        return <dynamic>[...nodes];
      case 'parentElement':
      case 'parentNode':
        return parent;
      case 'nextElementSibling':
        final l = parent?.els.toList() ?? [], i = l.indexOf(this);
        return i >= 0 && i + 1 < l.length ? l[i + 1] : null;
      case 'isConnected':
        return root is RootEl;
      case 'id':
        return id;
      case 'className':
        return attrs['class'] ?? '';
      case 'tagName':
        return tag.toUpperCase();
      case 'disabled':
      case 'hidden':
      case 'open':
        return attrs.containsKey(k);
      case 'value':
        return props[k] ?? attrs['value'] ?? (tag == 'select' ? _picked() : '');
      case 'checked':
        return props[k] ?? attrs.containsKey('checked');
      case 'src':
      case 'href':
        return attrs[k] ?? '';
      case 'scrollTop':
        _laid();
        return _whole(scrollTop);
      case 'scrollLeft':
        _laid();
        return _whole(scrollLeft);
      case 'scrollWidth':
        return _laid()?.scrollW.round() ?? 0;
      case 'scrollHeight':
        return _laid()?.scrollH.round() ?? 0;
      case 'clientWidth':
        return _laid()?.clientW.round() ?? 0;
      case 'clientHeight':
        return _laid()?.clientH.round() ?? 0;
      case 'offsetWidth':
        return _laid()?.w.round() ?? 0;
      case 'offsetHeight':
        return _laid()?.h.round() ?? 0;
      case 'offsetLeft':
      case 'offsetTop':
        final b = _laid();
        if (b == null) return 0;
        final o = b.offsetInParent();
        return (k == 'offsetLeft' ? o.dx : o.dy).round();
      case 'width':
      case 'height':
        return int.tryParse(attrs[k] ?? '') ?? props[k] ?? 0;
      case 'naturalWidth':
      case 'naturalHeight':
        final i = stage?.images.peek(attrs['src'] ?? '');
        return k == 'naturalWidth' ? i?.width ?? 0 : i?.height ?? 0;
      case 'complete':
        return stage?.images.peek(attrs['src'] ?? '') != null;
    }
    return props[k];
  }

  String _picked() {
    final o = all.where((e) => e.tag == 'option').toList();
    if (o.isEmpty) return '';
    final e = o.firstWhere(
      (e) => e.attrs.containsKey('selected'),
      orElse: () => o.first,
    );
    return e.attrs['value'] ?? e.text;
  }

  static num _whole(double v) => v == v.roundToDouble() ? v.toInt() : v;

  @override
  void set(String k, dynamic v) {
    switch (k) {
      case 'innerHTML':
        innerHTML = jsStr(v);
      case 'textContent':
      case 'innerText':
        final t = jsStr(v);
        if (nodes.length == 1 && nodes[0] is Tx) {
          if ((nodes[0] as Tx).data == t) return;
          (nodes[0] as Tx).data = t;
          stage?.textChanged(this);
          return;
        }
        clear();
        if (t.isNotEmpty) addRaw(Tx(t));
        _changed();
      case 'className':
        setAttr('class', jsStr(v));
      case 'id':
      case 'src':
      case 'title':
      case 'type':
      case 'alt':
      case 'href':
        setAttr(k, jsStr(v));
      case 'width':
      case 'height':
        props[k] = jsNum(v).toInt();
        attrs[k] = '${props[k]}';
        props['ctx'] = null;
      case 'disabled':
      case 'hidden':
      case 'open':
        setAttr(k, jsT(v) ? '' : null);
      case 'scrollTop':
      case 'scrollLeft':
        final b = _laid(), x = jsNum(v).toDouble();
        if (b == null) return;
        if (k == 'scrollTop') {
          scrollTop = x.clamp(0, b.maxScrollY).toDouble();
        } else {
          scrollLeft = x.clamp(0, b.maxScrollX).toDouble();
        }
        stage?.scrolled(this);
      case 'outerHTML':
        final p = parent;
        if (p == null) return;
        final i = p.nodes.indexOf(this), l = parseHtml(jsStr(v));
        remove();
        for (var j = 0; j < l.length; j++) {
          p.insert(i + j, l[j]);
        }
      case 'style':
        setAttr('style', jsStr(v));
      default:
        props[k] = v;
        if (k == 'value') stage?.valueChanged(this);
    }
  }

  @override
  bool has(String k) =>
      const {
        'animate',
        'focus',
        'remove',
        'closest',
        'querySelector',
        'scrollTo',
      }.contains(k) ||
      get(k) != null;

  @override
  dynamic call(String name, List<dynamic> a) {
    Nd node(dynamic v) => v is Nd ? v : Tx(jsStr(v));
    switch (name) {
      case 'querySelector':
        return query(jsStr(a[0]));
      case 'querySelectorAll':
        return queryAll(jsStr(a[0]));
      case 'closest':
        return closest(jsStr(a[0]));
      case 'matches':
        return parseSelectors(jsStr(a[0])).any((s) => s.matches(this));
      case 'contains':
        for (El? e = a[0] as El?; e != null; e = e.parent) {
          if (identical(e, this)) return true;
        }
        return false;
      case 'appendChild':
      case 'append':
        for (final x in a) {
          insert(nodes.length, node(x));
        }
        return a[0];
      case 'prepend':
        insert(0, node(a[0]));
        return null;
      case 'insertBefore':
        final i = a[1] == null ? nodes.length : nodes.indexOf(a[1] as Nd);
        insert(i < 0 ? nodes.length : i, a[0] as Nd);
        return a[0];
      case 'after':
      case 'before':
        final p = parent!;
        if (a[0] is El) (a[0] as El).remove();
        p.insert(p.nodes.indexOf(this) + (name == 'after' ? 1 : 0), node(a[0]));
        return null;
      case 'insertAdjacentHTML':
        final l = parseHtml(jsStr(a[1])), at = jsStr(a[0]);
        final into = at == 'beforeend' || at == 'afterbegin' ? this : parent!;
        var i = switch (at) {
          'beforeend' => nodes.length,
          'afterbegin' => 0,
          'beforebegin' => into.nodes.indexOf(this),
          _ => into.nodes.indexOf(this) + 1,
        };
        for (final n in l) {
          into.insert(i++, n);
        }
        return null;
      case 'remove':
        remove();
        return null;
      case 'removeChild':
        (a[0] as El).remove();
        return a[0];
      case 'replaceWith':
        final p = parent!, i = p.nodes.indexOf(this);
        remove();
        p.insert(i, node(a[0]));
        return null;
      case 'setAttribute':
        setAttr(jsStr(a[0]).toLowerCase(), jsStr(a[1]));
        return null;
      case 'getAttribute':
        return attrs[jsStr(a[0]).toLowerCase()];
      case 'hasAttribute':
        return attrs.containsKey(jsStr(a[0]).toLowerCase());
      case 'removeAttribute':
        setAttr(jsStr(a[0]).toLowerCase(), null);
        return null;
      case 'addEventListener':
        final o = a.length > 2 ? a[2] : null;
        listeners.add((
          jsStr(a[0]),
          a[1],
          o == true || o is Map && o['capture'] == true,
        ));
        return null;
      case 'removeEventListener':
        listeners.removeWhere((l) => l.$1 == a[0] && identical(l.$2, a[1]));
        return null;
      case 'getBoundingClientRect':
        stage?.flush();
        return stage?.rectOf(this) ?? rectMap(0, 0, 0, 0);
      case 'animate':
        return stage?.animate(this, a) ?? DeadAnim();
      case 'getAnimations':
        return <dynamic>[...?anims];
      case 'focus':
        stage?.focus(this);
        return null;
      case 'blur':
        stage?.blur(this);
        return null;
      case 'click':
        stage?.dispatch(this, 'click', {});
        return null;
      case 'setPointerCapture':
        stage?.captured = this;
        return null;
      case 'releasePointerCapture':
        stage?.captured = null;
        return null;
      case 'hasPointerCapture':
        return identical(stage?.captured, this);
      case 'scrollTo':
        final o = a[0];
        if (o is Map) {
          if (o['behavior'] == 'smooth') {
            stage?.smoothScroll(this, o);
          } else {
            if (o['left'] != null) set('scrollLeft', o['left']);
            if (o['top'] != null) set('scrollTop', o['top']);
          }
        }
        return null;
      case 'scrollIntoView':
        stage?.scrollIntoView(this);
        return null;
      case 'getContext':
        return props['ctx'] ??= Ctx2d(this);
      case 'cloneNode':
        return parseHtml(outerHTML).first;
    }
    final f = props[name];
    if (f is Function) return jsCall(f, a);
    throw UnsupportedError('<$tag>.$name()');
  }
}

Map<String, dynamic> rectMap(double x, double y, double w, double h) => {
  'left': x,
  'top': y,
  'width': w,
  'height': h,
  'right': x + w,
  'bottom': y + h,
  'x': x,
  'y': y,
};

class RootEl extends El {
  RootEl(this.owner) : super('html');
  final Stage owner;
}

class _StyleObj with JsHost {
  _StyleObj(this.e);
  final El e;
  @override
  dynamic get(String k) =>
      k == 'cssText' ? e.styleText : e.style[El.kebab(k)] ?? '';
  @override
  void set(String k, dynamic v) {
    if (k == 'cssText') {
      e.setAttr('style', null);
      e._style = null;
      e.setAttr('style', jsStr(v));
    } else {
      e.setStyle(El.kebab(k), v == null ? '' : jsStr(v));
    }
  }

  @override
  dynamic call(String name, List<dynamic> a) {
    final k = jsStr(a[0]);
    switch (name) {
      case 'setProperty':
        e.setStyle(k, jsStr(a[1]));
      case 'removeProperty':
        e.setStyle(k, '');
      case 'getPropertyValue':
        return e.style[k] ?? '';
    }
    return null;
  }
}

class _ClassObj with JsHost {
  _ClassObj(this.e);
  final El e;
  @override
  dynamic get(String k) => k == 'length' ? e.classes.length : null;
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) {
    final c = e.classes;
    void put(Set<String> n) => e.setAttr('class', n.join(' '));
    switch (name) {
      case 'add':
        put({...c, ...a.map(jsStr)});
      case 'remove':
        put(c.difference(a.map(jsStr).toSet()));
      case 'contains':
        return c.contains(jsStr(a[0]));
      case 'toggle':
        final k = jsStr(a[0]), on = a.length > 1 ? jsT(a[1]) : !c.contains(k);
        put(on ? {...c, k} : c.difference({k}));
        return on;
    }
    return null;
  }
}

class _DataObj with JsHost {
  _DataObj(this.e);
  final El e;
  @override
  dynamic get(String k) => e.attrs['data-${El.kebab(k)}'];
  @override
  void set(String k, dynamic v) => e.setAttr('data-${El.kebab(k)}', jsStr(v));
  @override
  dynamic call(String name, List<dynamic> a) {
    if (name == 'delete') e.setAttr('data-${El.kebab(jsStr(a[0]))}', null);
    return null;
  }
}
