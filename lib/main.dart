import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const KalkulatorDedeApp());

class KalkulatorDedeApp extends StatelessWidget {
  const KalkulatorDedeApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulator Dede',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1E5B7A),
      ),
      home: const KalkulatorPage(),
    );
  }
}

class HistItem {
  final String date, expr, res;
  HistItem(this.date, this.expr, this.res);
}

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({super.key});
  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  String _expr = '';
  String _prev = '';
  double _mem = 0.0;
  bool _histOpen = false;
  bool _sciOpen = false;
  bool _rad = false;
  final List<HistItem> _hist = [];
  static const _ops = {'×', '÷', '+', '-', '^', 'EE'};

  String _nowDate() {
    final d = DateTime.now();
    return '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
  }

  void _tapDigit(String v) => setState(() {
        _expr += v;
        _refreshPrev();
      });

  void _tapComma() => setState(() {
        final cur = _expr.split(RegExp(r'[×÷+\-^(),]')).last;
        if (!cur.contains(',')) {
          _expr += cur.isEmpty ? '0,' : ',';
          _refreshPrev();
        }
      });

  void _tapOp(String op) => setState(() {
        if (_expr.isEmpty) {
          if (op == '-') _expr = '-';
          return;
        }
        final l = _expr[_expr.length - 1];
        if (_ops.contains(l)) {
          _expr = _expr.substring(0, _expr.length - 1) + op;
        } else if (l != '(' && l != ',') {
          _expr += op;
        } else if (l == '(' && op == '-') {
          _expr += '-';
        }
        _refreshPrev();
      });

  void _tapParen(String p) => setState(() {
        if (p == '(') {
          if (_expr.isNotEmpty &&
              RegExp(r'[0-9,)π]').hasMatch(_expr[_expr.length - 1])) {
            _expr += '×';
          }
          _expr += '(';
        } else if ('('.allMatches(_expr).length >
                ')'.allMatches(_expr).length &&
            _expr.isNotEmpty) {
          final l = _expr[_expr.length - 1];
          if (!_ops.contains(l) && l != '(') _expr += ')';
        }
        _refreshPrev();
      });

  void _tapFn(String fn) => setState(() {
        if (_expr.isNotEmpty &&
            RegExp(r'[0-9,)π]').hasMatch(_expr[_expr.length - 1])) {
          _expr += '×';
        }
        _expr += '$fn(';
        _refreshPrev();
      });

  void _tapPi() => setState(() {
        if (_expr.isNotEmpty &&
            RegExp(r'[0-9,)π]').hasMatch(_expr[_expr.length - 1])) {
          _expr += '×';
        }
        _expr += 'π';
        _refreshPrev();
      });

  void _tapRand() => setState(() {
        final r = _fmt(math.Random().nextDouble());
        if (_expr.isNotEmpty &&
            RegExp(r'[0-9,)π]').hasMatch(_expr[_expr.length - 1])) {
          _expr += '×';
        }
        _expr += r;
        _refreshPrev();
      });

  void _tapPow2() => setState(() {
        if (_expr.isNotEmpty &&
            RegExp(r'[0-9,)π]').hasMatch(_expr[_expr.length - 1])) {
          _expr += '^2';
          _refreshPrev();
        }
      });

  void _tapPow3() => setState(() {
        if (_expr.isNotEmpty &&
            RegExp(r'[0-9,)π]').hasMatch(_expr[_expr.length - 1])) {
          _expr += '^3';
          _refreshPrev();
        }
      });

  void _tapInv() => setState(() {
        if (_expr.isNotEmpty) {
          _expr = '1÷($_expr)';
          _refreshPrev();
        }
      });

  void _tapFact() => setState(() {
        if (_expr.isNotEmpty &&
            RegExp(r'[0-9,)]').hasMatch(_expr[_expr.length - 1])) {
          _expr += '!';
          _refreshPrev();
        }
      });

  void _clear() => setState(() {
        _expr = '';
        _prev = '';
      });

  void _del() => setState(() {
        if (_expr.isNotEmpty) {
          _expr = _expr.substring(0, _expr.length - 1);
          _refreshPrev();
        }
      });

  void _sign() => setState(() {
        final m = RegExp(r'(-?\d+(?:,\d+)?)$').firstMatch(_expr);
        if (m != null) {
          final t = m.group(0)!;
          _expr = _expr.substring(0, m.start) +
              (t.startsWith('-') ? t.substring(1) : '-$t');
          _refreshPrev();
        }
      });

  void _pct() => setState(() {
        final m = RegExp(r'(\d+(?:,\d+)?)$').firstMatch(_expr);
        if (m != null) {
          final v = _parse(m.group(0)!);
          if (v != null) {
            _expr = _expr.substring(0, m.start) + _fmt(v / 100);
            _refreshPrev();
          }
        }
      });

  double? _cur() {
    if (_prev.isNotEmpty && _prev != 'Error') {
      final p = _parse(_prev);
      if (p != null) return p;
    }
    return _expr.isEmpty ? null : _eval(_close(_expr));
  }

  void _mc() => setState(() => _mem = 0);
  void _mr() => setState(() {
        if (_expr.isNotEmpty &&
            RegExp(r'[0-9,)π]').hasMatch(_expr[_expr.length - 1])) {
          _expr += '×';
        }
        _expr += _fmt(_mem);
        _refreshPrev();
      });
  void _mPlus() {
    final v = _cur();
    if (v != null) setState(() => _mem += v);
  }
  void _mMinus() {
    final v = _cur();
    if (v != null) setState(() => _mem -= v);
  }

  void _eq() {
    if (_expr.isEmpty) return;
    final v = _eval(_close(_expr));
    if (v != null) {
      final s = _fmt(v);
      setState(() {
        _prev = s;
        _hist.insert(0, HistItem(_nowDate(), _expr, s));
      });
    }
  }

  String _close(String s) {
    final o = '('.allMatches(s).length;
    final c = ')'.allMatches(s).length;
    return o > c ? '$s${')' * (o - c)}' : s;
  }

  void _refreshPrev() {
    if (_expr.isEmpty) {
      _prev = '';
      return;
    }
    var c = _expr;
    while (c.isNotEmpty &&
        (_ops.contains(c[c.length - 1]) || c.endsWith(','))) {
      c = c.substring(0, c.length - 1);
    }
    if (c.isEmpty) {
      _prev = '';
      return;
    }
    final v = _eval(_close(c));
    _prev = v != null ? _fmt(v) : '';
  }

  double? _parse(String s) =>
      double.tryParse(s.replaceAll('.', '').replaceAll(',', '.'));

  double? _eval(String raw) {
    try {
      var e = raw.replaceAll(' ', '');
      if (e.isEmpty) return null;
      e = e
          .replaceAllMapped(
            RegExp(r'\d{1,3}(?:\.\d{3})*(?:,\d+)?'),
            (m) => m.group(0)!.replaceAll('.', '').replaceAll(',', '.'),
          )
          .replaceAll(',', '.');
      e = e
          .replaceAllMapped(RegExp(r'10\^\('), (_) => 'tenpow(')
          .replaceAllMapped(RegExp(r'e\^\('), (_) => 'exp(');
      while (e.contains('!')) {
        final m = RegExp(r'(\d+(?:\.\d+)?|\([^()]+\))!').firstMatch(e);
        if (m == null) return null;
        final inn = m.group(1)!.startsWith('(') && m.group(1)!.endsWith(')')
            ? m.group(1)!.substring(1, m.group(1)!.length - 1)
            : m.group(1)!;
        final v = _arith(inn);
        if (v == null || v < 0 || v != v.roundToDouble() || v > 170) {
          return null;
        }
        double f = 1;
        for (int i = 2; i <= v.round(); i++) f *= i;
        e = e.replaceRange(m.start, m.end, f.toString());
      }
      final fnR = RegExp(
          r'(sinh|cosh|tanh|sin|cos|tan|ln|lg|sqrt|cbrt|tenpow|exp)\(([^()]+)\)');
      while (fnR.hasMatch(e)) {
        e = e.replaceAllMapped(fnR, (m) {
          final a = _arith(m.group(2)!);
          final r = a == null ? null : _fn(m.group(1)!, a);
          return r == null ? 'NaN' : r.toString();
        });
      }
      final pR = RegExp(r'\(([^()]+)\)');
      while (pR.hasMatch(e)) {
        e = e.replaceAllMapped(
            pR, (m) => (_arith(m.group(1)!)?.toString()) ?? 'NaN');
      }
      return _arith(e);
    } catch (_) {
      return null;
    }
  }

  double? _fn(String fn, double x) {
    final rad = _rad ? x : (x * math.pi / 180.0);
    switch (fn) {
      case 'sin':
        return math.sin(rad);
      case 'cos':
        return math.cos(rad);
      case 'tan':
        return math.cos(rad).abs() < 1e-12 ? null : math.tan(rad);
      case 'sinh':
        return (math.exp(x) - math.exp(-x)) / 2.0;
      case 'cosh':
        return (math.exp(x) + math.exp(-x)) / 2.0;
      case 'tanh':
        return (math.exp(x) - math.exp(-x)) / (math.exp(x) + math.exp(-x));
      case 'ln':
        return x > 0 ? math.log(x) : null;
      case 'lg':
        return x > 0 ? math.log(x) / math.ln10 : null;
      case 'sqrt':
        return x >= 0 ? math.sqrt(x) : null;
      case 'cbrt':
        return x >= 0
            ? math.pow(x, 1.0 / 3.0).toDouble()
            : -math.pow(-x, 1.0 / 3.0).toDouble();
      case 'tenpow':
        return math.pow(10.0, x).toDouble();
      case 'exp':
        return math.exp(x);
      default:
        return null;
    }
  }

  double? _arith(String expr) {
    try {
      var s = expr.replaceAll('π', math.pi.toString()).replaceAllMapped(
        RegExp(r'(\d+(?:\.\d+)?)[eE]([+-]?\d+)'),
        (m) {
          final b = double.tryParse(m.group(1)!);
          final ex = int.tryParse(m.group(2)!);
          return (b == null || ex == null)
              ? 'NaN'
              : (b * math.pow(10.0, ex)).toString();
        },
      );
      final toks = <String>[];
      final buf = StringBuffer();
      for (int i = 0; i < s.length; i++) {
        final ch = s[i];
        final un = ch == '-' && (i == 0 || _ops.contains(s[i - 1]));
        if (RegExp(r'[0-9.]').hasMatch(ch) || un) {
          buf.write(ch);
        } else if (_ops.contains(ch)) {
          if (buf.isEmpty) return null;
          toks.add(buf.toString());
          buf.clear();
          toks.add(ch);
        } else {
          return null;
        }
      }
      if (buf.isEmpty) return null;
      toks.add(buf.toString());
      final pw = <String>[];
      for (int i = 0; i < toks.length; i++) {
        if (toks[i] == 'EE') {
          if (pw.isEmpty || i + 1 >= toks.length) return null;
          final a = double.tryParse(pw.removeLast());
          final b = double.tryParse(toks[++i]);
          if (a == null || b == null) return null;
          pw.add((a * math.pow(10.0, b)).toString());
        } else {
          pw.add(toks[i]);
        }
      }
      while (pw.contains('^')) {
        final idx = pw.lastIndexOf('^');
        if (idx <= 0 || idx + 1 >= pw.length) return null;
        final b = double.tryParse(pw[idx - 1]);
        final ex = double.tryParse(pw[idx + 1]);
        if (b == null || ex == null) return null;
        pw.replaceRange(idx - 1, idx + 2, [math.pow(b, ex).toDouble().toString()]);
      }
      final md = <String>[];
      for (int i = 0; i < pw.length; i++) {
        final t = pw[i];
        if (t == '×' || t == '÷') {
          if (md.isEmpty || i + 1 >= pw.length) return null;
          final l = double.tryParse(md.removeLast());
          final r = double.tryParse(pw[++i]);
          if (l == null || r == null || (t == '÷' && r == 0)) return null;
          md.add((t == '×' ? l * r : l / r).toString());
        } else {
          md.add(t);
        }
      }
      double? tot = double.tryParse(md[0]);
      if (tot == null) return null;
      for (int i = 1; i + 1 < md.length; i += 2) {
        final n = double.tryParse(md[i + 1]);
        if (n == null) return null;
        tot = md[i] == '+' ? tot! + n : tot! - n;
      }
      return tot;
    } catch (_) {
      return null;
    }
  }

  String _fmt(double v) {
    if (v.isNaN || v.isInfinite) return 'Error';
    if (v.abs() < 1e-12) v = 0;
    if (v == v.roundToDouble() && v.abs() < 1e15) {
      return _grp(v.round().toString());
    }
    var f = v.toStringAsPrecision(10);
    if (f.contains('e') || f.contains('E')) return f.replaceAll('.', ',');
    f = f.replaceFirst(RegExp(r'\.?0+$'), '');
    final p = f.split('.');
    final ip = _grp(p[0]);
    return p.length > 1 && p[1].isNotEmpty ? '$ip,${p[1]}' : ip;
  }

  String _grp(String d) {
    final neg = d.startsWith('-');
    final raw = neg ? d.substring(1) : d;
    final ch = raw.split('').reversed.toList();
    final out = <String>[];
    for (int i = 0; i < ch.length; i++) {
      if (i > 0 && i % 3 == 0) out.add('.');
      out.add(ch[i]);
    }
    return (neg ? '-' : '') + out.reversed.join();
  }

  Widget _btn(
    String l, {
    required VoidCallback onTap,
    Color? bg,
    Color? fg,
    double fs = 22,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: bg ?? const Color(0xFFF3F4F6),
              foregroundColor: fg ?? const Color(0xFF111827),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              l,
              style: TextStyle(fontSize: fs, fontWeight: FontWeight.w400),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String l, VoidCallback onTap, {bool on = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: SizedBox(
        height: 38,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor:
                on ? const Color(0xFF1E5B7A) : const Color(0xFFF3F4F6),
            foregroundColor: on ? Colors.white : const Color(0xFF374151),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 13),
          ),
          child: Text(
            l,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _histView() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6).withOpacity(0.96),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _hist.isNotEmpty ? _hist.first.date : _nowDate(),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF1E5B7A),
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _histOpen = false),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          Expanded(
            child: _hist.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada riwayat perhitungan',
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  )
                : ListView.separated(
                    itemCount: _hist.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final it = _hist[i];
                      return InkWell(
                        onTap: () => setState(() {
                          _expr = it.expr;
                          _prev = it.res;
                          _histOpen = false;
                        }),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              it.expr,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            Text(
                              '=${it.res}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          TextButton(
            onPressed: () => setState(() => _hist.clear()),
            child: const Text(
              'Bersihkan riwayat',
              style: TextStyle(
                color: Color(0xFF1E5B7A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const opBg = Color(0xFFE5EEF5);
    const opFg = Color(0xFF1E5B7A);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.12,
            child: Image.asset(
              'assets/bg_tema.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                                content: Text('Kalkulator Dede'),
                                duration: Duration(seconds: 1))),
                        icon: const Icon(Icons.add, color: Color(0xFF374151)),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => _sciOpen = !_sciOpen),
                        icon: Icon(
                          Icons.settings_outlined,
                          color: _sciOpen ? opFg : const Color(0xFF374151),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Text(
                            _expr.isEmpty ? '0' : _expr,
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _prev,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () =>
                                setState(() => _histOpen = !_histOpen),
                            icon: Icon(
                              Icons.history,
                              color:
                                  _histOpen ? opFg : const Color(0xFF6B7280),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => _sciOpen = !_sciOpen),
                            icon: Icon(
                              Icons.calculate_outlined,
                              color: _sciOpen ? opFg : const Color(0xFF6B7280),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const KursPage(),
                              ),
                            ),
                            icon: const Icon(
                              Icons.currency_exchange,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                      if (_mem != 0)
                        Text(
                          'M: ${_fmt(_mem)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: opFg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_sciOpen)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        _chip('(', () => _tapParen('(')),
                        _chip(')', () => _tapParen(')')),
                        _chip('x²', _tapPow2),
                        _chip('x³', _tapPow3),
                        _chip('xʸ', () => _tapOp('^')),
                        _chip('10ˣ', () => _tapFn('10^')),
                        _chip('1/x', _tapInv),
                        _chip('x!', _tapFact),
                        _chip('√', () => _tapFn('sqrt')),
                        _chip('∛', () => _tapFn('cbrt')),
                        _chip('lg', () => _tapFn('lg')),
                        _chip('ln', () => _tapFn('ln')),
                        _chip('sin', () => _tapFn('sin')),
                        _chip('cos', () => _tapFn('cos')),
                        _chip('tan', () => _tapFn('tan')),
                        _chip('sinh', () => _tapFn('sinh')),
                        _chip('cosh', () => _tapFn('cosh')),
                        _chip('tanh', () => _tapFn('tanh')),
                        _chip('eˣ', () => _tapFn('exp')),
                        _chip(
                          _rad ? 'Rad' : 'Deg',
                          () => setState(() => _rad = !_rad),
                          on: _rad,
                        ),
                        _chip('π', _tapPi),
                        _chip('EE', () => _tapOp('EE')),
                        _chip('Rand', _tapRand),
                      ],
                    ),
                  ),
                if (_histOpen)
                  Expanded(flex: 2, child: _histView())
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 14),
                    child: Column(
                      children: [
                        Row(children: [
                          _btn('mc',
                              onTap: _mc,
                              fg: const Color(0xFF4B5563),
                              fs: 18),
                          _btn('m+',
                              onTap: _mPlus,
                              fg: const Color(0xFF4B5563),
                              fs: 18),
                          _btn('m-',
                              onTap: _mMinus,
                              fg: const Color(0xFF4B5563),
                              fs: 18),
                          _btn('mr',
                              onTap: _mr,
                              fg: const Color(0xFF4B5563),
                              fs: 18),
                        ]),
                        Row(children: [
                          _btn('AC', onTap: _clear, fg: opFg),
                          _btn('⌫', onTap: _del, fg: opFg),
                          _btn('+/-', onTap: _sign),
                          _btn('÷',
                              onTap: () => _tapOp('÷'),
                              bg: opBg,
                              fg: opFg),
                        ]),
                        Row(children: [
                          _btn('7', onTap: () => _tapDigit('7')),
                          _btn('8', onTap: () => _tapDigit('8')),
                          _btn('9', onTap: () => _tapDigit('9')),
                          _btn('×',
                              onTap: () => _tapOp('×'),
                              bg: opBg,
                              fg: opFg),
                        ]),
                        Row(children: [
                          _btn('4', onTap: () => _tapDigit('4')),
                          _btn('5', onTap: () => _tapDigit('5')),
                          _btn('6', onTap: () => _tapDigit('6')),
                          _btn('-',
                              onTap: () => _tapOp('-'),
                              bg: opBg,
                              fg: opFg),
                        ]),
                        Row(children: [
                          _btn('1', onTap: () => _tapDigit('1')),
                          _btn('2', onTap: () => _tapDigit('2')),
                          _btn('3', onTap: () => _tapDigit('3')),
                          _btn('+',
                              onTap: () => _tapOp('+'),
                              bg: opBg,
                              fg: opFg),
                        ]),
                        Row(children: [
                          _btn('%', onTap: _pct),
                          _btn('0', onTap: () => _tapDigit('0')),
                          _btn(',', onTap: _tapComma),
                          _btn('=', onTap: _eq, bg: opFg, fg: Colors.white),
                        ]),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class KursPage extends StatefulWidget {
  const KursPage({super.key});
  @override
  State<KursPage> createState() => _KursPageState();
}

class _KursPageState extends State<KursPage> {
  static const _names = {
    'USD': 'Dolar AS',
    'IDR': 'Rupiah Indonesia',
    'EUR': 'Euro',
    'SGD': 'Dolar Singapura',
    'JPY': 'Yen Jepang',
    'MYR': 'Ringgit Malaysia',
  };
  static const _rates = {
    'USD': 1.0,
    'IDR': 18424.6856,
    'EUR': 0.92,
    'SGD': 1.34,
    'JPY': 153.5,
    'MYR': 4.45,
  };
  String _from = 'USD';
  String _to = 'IDR';
  String _amt = '1';

  double _conv() {
    final v =
        double.tryParse(_amt.replaceAll('.', '').replaceAll(',', '.')) ?? 0.0;
    return (v / (_rates[_from] ?? 1.0)) * (_rates[_to] ?? 1.0);
  }

  String _fmtR(double v) {
    var s = v.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    final p = s.split('.');
    final ch = p[0].split('').reversed.toList();
    final g = <String>[];
    for (int i = 0; i < ch.length; i++) {
      if (i > 0 && i % 3 == 0) g.add('.');
      g.add(ch[i]);
    }
    final ip = g.reversed.join();
    return p.length > 1 && p[1].isNotEmpty ? '$ip,${p[1]}' : ip;
  }

  void _pad(String k) => setState(() {
        if (k == 'AC') {
          _amt = '0';
        } else if (k == '⌫') {
          _amt = _amt.length <= 1 ? '0' : _amt.substring(0, _amt.length - 1);
        } else if (k == ',') {
          if (!_amt.contains(',')) _amt = '$_amt,';
        } else {
          _amt = _amt == '0' ? (k == '00' ? '0' : k) : '$_amt$k';
        }
      });

  Future<void> _pick(bool isFrom) async {
    final sel = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => ListView(
        children: _names.entries
            .map((e) => ListTile(
                  title: Text('${e.value} ${e.key}'),
                  onTap: () => Navigator.pop(ctx, e.key),
                ))
            .toList(),
      ),
    );
    if (sel != null) {
      setState(() {
        if (isFrom) {
          _from = sel;
        } else {
          _to = sel;
        }
      });
    }
  }

  Widget _k(
    String l, {
    required VoidCallback onTap,
    Color? bg,
    Color? fg,
    int span = 1,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: span == 2 ? 128 : 58,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: bg ?? const Color(0xFFF3F4F6),
              foregroundColor: fg ?? const Color(0xFF111827),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              l,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w400),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const opBg = Color(0xFFE5EEF5);
    const opFg = Color(0xFF1E5B7A);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.12,
            child: Image.asset(
              'assets/bg_tema.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.chevron_left, size: 28),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Nilai tukar',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InkWell(
                        onTap: () => _pick(true),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${_names[_from]} ',
                                  style: const TextStyle(
                                      fontSize: 16, color: Color(0xFF374151)),
                                ),
                                Text(
                                  _from,
                                  style: const TextStyle(
                                      fontSize: 13, color: Color(0xFF6B7280)),
                                ),
                              ],
                            ),
                            const Icon(Icons.chevron_right,
                                color: Color(0xFF6B7280)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _amt,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const Divider(height: 28),
                      InkWell(
                        onTap: () => _pick(false),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${_names[_to]} ',
                                  style: const TextStyle(
                                      fontSize: 16, color: Color(0xFF374151)),
                                ),
                                Text(
                                  _to,
                                  style: const TextStyle(
                                      fontSize: 13, color: Color(0xFF6B7280)),
                                ),
                              ],
                            ),
                            const Icon(Icons.chevron_right,
                                color: Color(0xFF6B7280)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _fmtR(_conv()),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const Divider(height: 28),
                    ],
                  ),
                ),
                const Spacer(),
                const Text(
                  'Sumber data: Kalkulator Dede (Kurs Referensi)',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: Column(
                    children: [
                      Row(children: [
                        _k('AC', onTap: () => _pad('AC'), fg: opFg),
                        _k('⌫', onTap: () => _pad('⌫'), fg: opFg),
                        _k('×',
                            onTap: () => _pad('00'), bg: opBg, fg: opFg),
                        _k('÷', onTap: () {}, bg: opBg, fg: opFg),
                      ]),
                      Row(children: [
                        _k('7', onTap: () => _pad('7')),
                        _k('8', onTap: () => _pad('8')),
                        _k('9', onTap: () => _pad('9')),
                        _k('-', onTap: () {}, bg: opBg, fg: opFg),
                      ]),
                      Row(children: [
                        _k('4', onTap: () => _pad('4')),
                        _k('5', onTap: () => _pad('5')),
                        _k('6', onTap: () => _pad('6')),
                        _k('+', onTap: () {}, bg: opBg, fg: opFg),
                      ]),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(children: [
                              Row(children: [
                                _k('1', onTap: () => _pad('1')),
                                _k('2', onTap: () => _pad('2')),
                                _k('3', onTap: () => _pad('3')),
                              ]),
                              Row(children: [
                                _k('00', onTap: () => _pad('00')),
                                _k('0', onTap: () => _pad('0')),
                                _k(',', onTap: () => _pad(',')),
                              ]),
                            ]),
                          ),
                          _k('=',
                              onTap: () => setState(() {}),
                              bg: opFg,
                              fg: Colors.white,
                              span: 2),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
