import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const KalkulatorDedeApp());
}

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

class HistoryEntry {
  final String dateStr;
  final String expression;
  final String result;

  HistoryEntry({
    required this.dateStr,
    required this.expression,
    required this.result,
  });
}

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({super.key});

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  String _expression = '';
  String _previewResult = '';
  double _memoryValue = 0.0;
  bool _showHistory = false;
  bool _showScientific = false;
  bool _isRadians = false;
  final List<HistoryEntry> _history = [];

  static const Set<String> _binaryOps = {'×', '÷', '+', '-', '^', 'EE'};

  String _todayString() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y.$m.$d';
  }

  void _onDigitPress(String digit) {
    setState(() {
      _expression += digit;
      _updatePreview();
    });
  }

  void _onDecimalPress() {
    setState(() {
      final parts = _expression.split(RegExp(r'[×÷+\-^(),]'));
      final currentToken = parts.isNotEmpty ? parts.last : '';
      if (!currentToken.contains(',')) {
        _expression += currentToken.isEmpty ? '0,' : ',';
        _updatePreview();
      }
    });
  }

  void _onOperatorPress(String op) {
    setState(() {
      if (_expression.isEmpty) {
        if (op == '-') {
          _expression = '-';
        }
        return;
      }
      final lastChar = _expression[_expression.length - 1];
      if (_binaryOps.contains(lastChar)) {
        _expression = _expression.substring(0, _expression.length - 1) + op;
      } else if (lastChar != '(' && lastChar != ',') {
        _expression += op;
      } else if (lastChar == '(' && op == '-') {
        _expression += '-';
      }
      _updatePreview();
    });
  }

  void _onOpenParen() {
    setState(() {
      if (_expression.isNotEmpty) {
        final last = _expression[_expression.length - 1];
        if (RegExp(r'[0-9,)π]').hasMatch(last)) {
          _expression += '×';
        }
      }
      _expression += '(';
      _updatePreview();
    });
  }

  void _onCloseParen() {
    setState(() {
      final openCount = '('.allMatches(_expression).length;
      final closeCount = ')'.allMatches(_expression).length;
      if (openCount > closeCount && _expression.isNotEmpty) {
        final last = _expression[_expression.length - 1];
        if (!_binaryOps.contains(last) && last != '(') {
          _expression += ')';
          _updatePreview();
        }
      }
    });
  }

  void _onFuncPrefix(String fn) {
    setState(() {
      if (_expression.isNotEmpty) {
        final last = _expression[_expression.length - 1];
        if (RegExp(r'[0-9,)π]').hasMatch(last)) {
          _expression += '×';
        }
      }
      _expression += '$fn(';
      _updatePreview();
    });
  }

  void _onConstantPi() {
    setState(() {
      if (_expression.isNotEmpty) {
        final last = _expression[_expression.length - 1];
        if (RegExp(r'[0-9,)π]').hasMatch(last)) {
          _expression += '×';
        }
      }
      _expression += 'π';
      _updatePreview();
    });
  }

  void _onRand() {
    setState(() {
      final r = math.Random().nextDouble();
      final formatted = _formatNumber(r);
      if (_expression.isNotEmpty) {
        final last = _expression[_expression.length - 1];
        if (RegExp(r'[0-9,)π]').hasMatch(last)) {
          _expression += '×';
        }
      }
      _expression += formatted;
      _updatePreview();
    });
  }

  void _onPostfixPower(String expSuffix) {
    setState(() {
      if (_expression.isEmpty) return;
      final last = _expression[_expression.length - 1];
      if (RegExp(r'[0-9,)π]').hasMatch(last)) {
        _expression += expSuffix;
        _updatePreview();
      }
    });
  }

  void _onReciprocal() {
    setState(() {
      if (_expression.isEmpty) return;
      _expression = '1÷($_expression)';
      _updatePreview();
    });
  }

  void _onFactorial() {
    setState(() {
      if (_expression.isEmpty) return;
      final last = _expression[_expression.length - 1];
      if (RegExp(r'[0-9,)]').hasMatch(last)) {
        _expression += '!';
        _updatePreview();
      }
    });
  }

  void _onClearAll() {
    setState(() {
      _expression = '';
      _previewResult = '';
    });
  }

  void _onBackspace() {
    setState(() {
      if (_expression.isNotEmpty) {
        _expression = _expression.substring(0, _expression.length - 1);
        _updatePreview();
      }
    });
  }

  void _onToggleSign() {
    setState(() {
      if (_expression.isEmpty) return;
      final match = RegExp(r'(-?\d+(?:,\d+)?)$').firstMatch(_expression);
      if (match != null) {
        final token = match.group(0)!;
        final start = match.start;
        final toggled =
            token.startsWith('-') ? token.substring(1) : '-$token';
        _expression = _expression.substring(0, start) + toggled;
        _updatePreview();
      }
    });
  }

  void _onPercent() {
    setState(() {
      final match = RegExp(r'(\d+(?:,\d+)?)$').firstMatch(_expression);
      if (match != null) {
        final numVal = _parseFormattedNum(match.group(0)!);
        if (numVal != null) {
          final pct = _formatNumber(numVal / 100.0);
          _expression = _expression.substring(0, match.start) + pct;
          _updatePreview();
        }
      }
    });
  }

  double? _currentValue() {
    if (_previewResult.isNotEmpty && _previewResult != 'Error') {
      final parsed = _parseFormattedNum(_previewResult);
      if (parsed != null) return parsed;
    }
    if (_expression.isEmpty) return null;
    final completed = _autoCloseParens(_expression);
    return _evaluateMath(completed);
  }

  void _onMemoryClear() {
    setState(() {
      _memoryValue = 0.0;
    });
  }

  void _onMemoryRecall() {
    setState(() {
      final memText = _formatNumber(_memoryValue);
      if (_expression.isNotEmpty) {
        final last = _expression[_expression.length - 1];
        if (RegExp(r'[0-9,)π]').hasMatch(last)) {
          _expression += '×';
        }
      }
      _expression += memText;
      _updatePreview();
    });
  }

  void _onMemoryAdd() {
    final val = _currentValue();
    if (val != null) {
      setState(() {
        _memoryValue += val;
      });
    }
  }

  void _onMemorySub() {
    final val = _currentValue();
    if (val != null) {
      setState(() {
        _memoryValue -= val;
      });
    }
  }

  void _onEquals() {
    if (_expression.isEmpty) return;
    final completed = _autoCloseParens(_expression);
    final value = _evaluateMath(completed);
    if (value != null) {
      final formatted = _formatNumber(value);
      setState(() {
        _previewResult = formatted;
        _history.insert(
          0,
          HistoryEntry(
            dateStr: _todayString(),
            expression: _expression,
            result: formatted,
          ),
        );
      });
    }
  }

  String _autoCloseParens(String input) {
    final openCount = '('.allMatches(input).length;
    final closeCount = ')'.allMatches(input).length;
    if (openCount > closeCount) {
      return input + (')' * (openCount - closeCount));
    }
    return input;
  }

  void _updatePreview() {
    if (_expression.isEmpty) {
      _previewResult = '';
      return;
    }
    String clean = _expression;
    while (clean.isNotEmpty &&
        (_binaryOps.contains(clean[clean.length - 1]) ||
            clean.endsWith(','))) {
      clean = clean.substring(0, clean.length - 1);
    }
    if (clean.isEmpty) {
      _previewResult = '';
      return;
    }
    final completed = _autoCloseParens(clean);
    final value = _evaluateMath(completed);
    _previewResult = value != null ? _formatNumber(value) : '';
  }

  double? _parseFormattedNum(String raw) {
    final cleaned = raw.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  double? _evaluateMath(String rawExpr) {
    try {
      String expr = rawExpr.replaceAll(' ', '');
      if (expr.isEmpty) return null;

      expr = expr.replaceAllMapped(
        RegExp(r'\d{1,3}(?:\.\d{3})*(?:,\d+)?'),
        (m) => m.group(0)!.replaceAll('.', '').replaceAll(',', '.'),
      );
      expr = expr.replaceAll(',', '.');

      expr = expr.replaceAllMapped(RegExp(r'10\^\('), (_) => 'tenpow(');
      expr = expr.replaceAllMapped(RegExp(r'e\^\('), (_) => 'exp(');

      while (expr.contains('!')) {
        final match = RegExp(r'(\d+(?:\.\d+)?|\([^()]+\))!').firstMatch(expr);
        if (match == null) return null;
        final inner = match.group(1)!;
        final innerStr = inner.startsWith('(') && inner.endsWith(')')
            ? inner.substring(1, inner.length - 1)
            : inner;
        final val = _evalSimpleArithmetic(innerStr);
        if (val == null || val < 0 || val != val.roundToDouble() || val > 170) {
          return null;
        }
        double fact = 1;
        for (int i = 2; i <= val.round(); i++) {
          fact *= i;
        }
        expr = expr.replaceRange(match.start, match.end, fact.toString());
      }

      final funcRegex = RegExp(
        r'(sinh|cosh|tanh|sin|cos|tan|ln|lg|sqrt|cbrt|tenpow|exp)\(([^()]+)\)',
      );
      while (funcRegex.hasMatch(expr)) {
        expr = expr.replaceAllMapped(funcRegex, (m) {
          final fnName = m.group(1)!;
          final argVal = _evalSimpleArithmetic(m.group(2)!);
          if (argVal == null) return 'NaN';
          final res = _applyFunction(fnName, argVal);
          return res == null ? 'NaN' : res.toString();
        });
      }

      final parenRegex = RegExp(r'\(([^()]+)\)');
      while (parenRegex.hasMatch(expr)) {
        expr = expr.replaceAllMapped(parenRegex, (m) {
          final val = _evalSimpleArithmetic(m.group(1)!);
          return val == null ? 'NaN' : val.toString();
        });
      }

      return _evalSimpleArithmetic(expr);
    } catch (_) {
      return null;
    }
  }

  double? _applyFunction(String fn, double x) {
    double toAngle(double v) => _isRadians ? v : (v * math.pi / 180.0);
    switch (fn) {
      case 'sin':
        return math.sin(toAngle(x));
      case 'cos':
        return math.cos(toAngle(x));
      case 'tan':
        final rad = toAngle(x);
        if ((math.cos(rad)).abs() < 1e-12) return null;
        return math.tan(rad);
      case 'sinh':
        return (math.exp(x) - math.exp(-x)) / 2.0;
      case 'cosh':
        return (math.exp(x) + math.exp(-x)) / 2.0;
      case 'tanh':
        final ep = math.exp(x);
        final en = math.exp(-x);
        return (ep - en) / (ep + en);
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

  double? _evalSimpleArithmetic(String expr) {
    try {
      String s = expr.replaceAll('π', math.pi.toString());
      s = s.replaceAllMapped(
        RegExp(r'(\d+(?:\.\d+)?)[eE]([+-]?\d+)'),
        (m) {
          final base = double.tryParse(m.group(1)!);
          final expVal = int.tryParse(m.group(2)!);
          if (base == null || expVal == null) return 'NaN';
          return (base * math.pow(10.0, expVal)).toString();
        },
      );

      final tokens = <String>[];
      final buf = StringBuffer();
      for (int i = 0; i < s.length; i++) {
        final ch = s[i];
        final isUnaryMinus =
            ch == '-' && (i == 0 || _binaryOps.contains(s[i - 1]));
        if (RegExp(r'[0-9.]').hasMatch(ch) || isUnaryMinus) {
          buf.write(ch);
        } else if (_binaryOps.contains(ch)) {
          if (buf.isEmpty) return null;
          tokens.add(buf.toString());
          buf.clear();
          tokens.add(ch);
        } else {
          return null;
        }
      }
      if (buf.isEmpty) return null;
      tokens.add(buf.toString());

      final powList = <String>[];
      int i = 0;
      while (i < tokens.length) {
        final t = tokens[i];
        if (t == 'EE') {
          if (powList.isEmpty || i + 1 >= tokens.length) return null;
          final a = double.tryParse(powList.removeLast());
          final b = double.tryParse(tokens[i + 1]);
          if (a == null || b == null) return null;
          powList.add((a * math.pow(10.0, b)).toString());
          i += 2;
        } else {
          powList.add(t);
          i += 1;
        }
      }

      while (powList.contains('^')) {
        int lastPowIdx = powList.lastIndexOf('^');
        if (lastPowIdx <= 0 || lastPowIdx + 1 >= powList.length) return null;
        final base = double.tryParse(powList[lastPowIdx - 1]);
        final expVal = double.tryParse(powList[lastPowIdx + 1]);
        if (base == null || expVal == null) return null;
        final res = math.pow(base, expVal).toDouble();
        powList.replaceRange(lastPowIdx - 1, lastPowIdx + 2, [res.toString()]);
      }

      final mulDivList = <String>[];
      i = 0;
      while (i < powList.length) {
        final t = powList[i];
        if (t == '×' || t == '÷') {
          if (mulDivList.isEmpty || i + 1 >= powList.length) return null;
          final left = double.tryParse(mulDivList.removeLast());
          final right = double.tryParse(powList[i + 1]);
          if (left == null || right == null) return null;
          if (t == '÷' && right == 0) return null;
          final res = t == '×' ? left * right : left / right;
          mulDivList.add(res.toString());
          i += 2;
        } else {
          mulDivList.add(t);
          i += 1;
        }
      }

      double? total = double.tryParse(mulDivList[0]);
      if (total == null) return null;
      i = 1;
      while (i + 1 < mulDivList.length) {
        final op = mulDivList[i];
        final nxt = double.tryParse(mulDivList[i + 1]);
        if (nxt == null) return null;
        if (op == '+') {
          total = total! + nxt;
        } else if (op == '-') {
          total = total! - nxt;
        }
        i += 2;
      }
      return total;
    } catch (_) {
      return null;
    }
  }

  String _formatNumber(double val) {
    if (val.isNaN || val.isInfinite) return 'Error';
    if (val.abs() < 1e-12) val = 0.0;
    if (val == val.roundToDouble() && val.abs() < 1e15) {
      return _addThousandSeparator(val.round().toString());
    }
    String fixed = val.toStringAsPrecision(10);
    if (fixed.contains('e') || fixed.contains('E')) {
      return fixed.replaceAll('.', ',');
    }
    fixed = fixed.replaceFirst(RegExp(r'\.?0+$'), '');
    final parts = fixed.split('.');
    final intPart = _addThousandSeparator(parts[0]);
    if (parts.length > 1 && parts[1].isNotEmpty) {
      return '$intPart,${parts[1]}';
    }
    return intPart;
  }

  String _addThousandSeparator(String digits) {
    final neg = digits.startsWith('-');
    final raw = neg ? digits.substring(1) : digits;
    final chars = raw.split('').reversed.toList();
    final out = <String>[];
    for (int i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) out.add('.');
      out.add(chars[i]);
    }
    final formatted = out.reversed.join();
    return neg ? '-$formatted' : formatted;
  }

  Widget _buildKey(
    String label, {
    required VoidCallback onTap,
    Color? bgColor,
    Color? textColor,
    double fontSize = 22,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: bgColor ?? const Color(0xFFF3F4F6),
              foregroundColor: textColor ?? const Color(0xFF111827),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSciChip(String label, VoidCallback onTap, {bool active = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: SizedBox(
        height: 38,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor:
                active ? const Color(0xFF1E5B7A) : const Color(0xFFF3F4F6),
            foregroundColor:
                active ? Colors.white : const Color(0xFF374151),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 13),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryDrawerPanel() {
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
                _history.isNotEmpty ? _history.first.dateStr : _todayString(),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF1E5B7A),
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _showHistory = false),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          Expanded(
            child: _history.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada riwayat perhitungan',
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  )
                : ListView.separated(
                    itemCount: _history.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final item = _history[idx];
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _expression = item.expression;
                            _previewResult = item.result;
                            _showHistory = false;
                          });
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              item.expression,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            Text(
                              '=${item.result}',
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
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => setState(() => _history.clear()),
              child: const Text(
                'Bersihkan riwayat',
                style: TextStyle(
                  color: Color(0xFF1E5B7A),
                  fontWeight: FontWeight.w600,
                ),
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kalkulator Dede siap digunakan'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add, color: Color(0xFF374151)),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _showScientific = !_showScientific),
                        icon: Icon(
                          Icons.settings_outlined,
                          color: _showScientific
                              ? const Color(0xFF1E5B7A)
                              : const Color(0xFF374151),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Text(
                            _expression.isEmpty ? '0' : _expression,
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _previewResult,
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
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => setState(() => _showHistory = !_showHistory),
                            icon: Icon(
                              Icons.history,
                              color: _showHistory
                                  ? const Color(0xFF1E5B7A)
                                  : const Color(0xFF6B7280),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _showScientific = !_showScientific),
                            icon: Icon(
                              Icons.calculate_outlined,
                              color: _showScientific
                                  ? const Color(0xFF1E5B7A)
                                  : const Color(0xFF6B7280),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const NilaiTukarPage(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.currency_exchange,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                      if (_memoryValue != 0)
                        Text(
                          'M: ${_formatNumber(_memoryValue)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1E5B7A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_showScientific)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        _buildSciChip('(', _onOpenParen),
                        _buildSciChip(')', _onCloseParen),
                        _buildSciChip('x²', () => _onPostfixPower('^2')),
                        _buildSciChip('x³', () => _onPostfixPower('^3')),
                        _buildSciChip('xʸ', () => _onOperatorPress('^')),
                        _buildSciChip('10ˣ', () => _onFuncPrefix('10^')),
                        _buildSciChip('1/x', _onReciprocal),
                        _buildSciChip('x!', _onFactorial),
                        _buildSciChip('√', () => _onFuncPrefix('sqrt')),
                        _buildSciChip('∛', () => _onFuncPrefix('cbrt')),
                        _buildSciChip('lg', () => _onFuncPrefix('lg')),
                        _buildSciChip('ln', () => _onFuncPrefix('ln')),
                        _buildSciChip('sin', () => _onFuncPrefix('sin')),
                        _buildSciChip('cos', () => _onFuncPrefix('cos')),
                        _buildSciChip('tan', () => _onFuncPrefix('tan')),
                        _buildSciChip('sinh', () => _onFuncPrefix('sinh')),
                        _buildSciChip('cosh', () => _onFuncPrefix('cosh')),
                        _buildSciChip('tanh', () => _onFuncPrefix('tanh')),
                        _buildSciChip('eˣ', () => _onFuncPrefix('exp')),
                        _buildSciChip(
                          _isRadians ? 'Rad' : 'Deg',
                          () => setState(() => _isRadians = !_isRadians),
                          active: _isRadians,
                        ),
                        _buildSciChip('π', _onConstantPi),
                        _buildSciChip('EE', () => _onOperatorPress('EE')),
                        _buildSciChip('Rand', _onRand),
                      ],
                    ),
                  ),
                if (_showHistory)
                  Expanded(
                    flex: 2,
                    child: _buildHistoryDrawerPanel(),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _buildKey('mc', onTap: _onMemoryClear, textColor: const Color(0xFF4B5563), fontSize: 18),
                            _buildKey('m+', onTap: _onMemoryAdd, textColor: const Color(0xFF4B5563), fontSize: 18),
                            _buildKey('m-', onTap: _onMemorySub, textColor: const Color(0xFF4B5563), fontSize: 18),
                            _buildKey('mr', onTap: _onMemoryRecall, textColor: const Color(0xFF4B5563), fontSize: 18),
                          ],
                        ),
                        Row(
                          children: [
                            _buildKey('AC', onTap: _onClearAll, textColor: opFg),
                            _buildKey('⌫', onTap: _onBackspace, textColor: opFg),
                            _buildKey('+/-', onTap: _onToggleSign),
                            _buildKey('÷', onTap: () => _onOperatorPress('÷'), bgColor: opBg, textColor: opFg),
                          ],
                        ),
                        Row(
                          children: [
                            _buildKey('7', onTap: () => _onDigitPress('7')),
                            _buildKey('8', onTap: () => _onDigitPress('8')),
                            _buildKey('9', onTap: () => _onDigitPress('9')),
                            _buildKey('×', onTap: () => _onOperatorPress('×'), bgColor: opBg, textColor: opFg),
                          ],
                        ),
                        Row(
                          children: [
                            _buildKey('4', onTap: () => _onDigitPress('4')),
                            _buildKey('5', onTap: () => _onDigitPress('5')),
                            _buildKey('6', onTap: () => _onDigitPress('6')),
                            _buildKey('-', onTap: () => _onOperatorPress('-'), bgColor: opBg, textColor: opFg),
                          ],
                        ),
                        Row(
                          children: [
                            _buildKey('1', onTap: () => _onDigitPress('1')),
                            _buildKey('2', onTap: () => _onDigitPress('2')),
                            _buildKey('3', onTap: () => _onDigitPress('3')),
                            _buildKey('+', onTap: () => _onOperatorPress('+'), bgColor: opBg, textColor: opFg),
                          ],
                        ),
                        Row(
                          children: [
                            _buildKey('%', onTap: _onPercent),
                            _buildKey('0', onTap: () => _onDigitPress('0')),
                            _buildKey(',', onTap: _onDecimalPress),
                            _buildKey('=', onTap: _onEquals, bgColor: opFg, textColor: Colors.white),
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

class NilaiTukarPage extends StatefulWidget {
  const NilaiTukarPage({super.key});

  @override
  State<NilaiTukarPage> createState() => _NilaiTukarPageState();
}

class _NilaiTukarPageState extends State<NilaiTukarPage> {
  static const Map<String, String> _currencyNames = {
    'USD': 'Dolar AS',
    'IDR': 'Rupiah Indonesia',
    'EUR': 'Euro',
    'SGD': 'Dolar Singapura',
    'JPY': 'Yen Jepang',
    'MYR': 'Ringgit Malaysia',
  };

  static const Map<String, double> _usdRates = {
    'USD': 1.0,
    'IDR': 18424.6856,
    'EUR': 0.92,
    'SGD': 1.34,
    'JPY': 153.5,
    'MYR': 4.45,
  };

  String _fromCode = 'USD';
  String _toCode = 'IDR';
  String _amountInput = '1';

  double _convertedValue() {
    final cleaned = _amountInput.replaceAll('.', '').replaceAll(',', '.');
    final amt = double.tryParse(cleaned) ?? 0.0;
    final fromRate = _usdRates[_fromCode] ?? 1.0;
    final toRate = _usdRates[_toCode] ?? 1.0;
    final inUsd = amt / fromRate;
    return inUsd * toRate;
  }

  String _formatRateNumber(double val, {int maxDecimals = 4}) {
    if (val == val.roundToDouble() && maxDecimals == 0) {
      return val.round().toString();
    }
    String s = val.toStringAsFixed(maxDecimals);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    final parts = s.split('.');
    final intChars = parts[0].split('').reversed.toList();
    final grouped = <String>[];
    for (int i = 0; i < intChars.length; i++) {
      if (i > 0 && i % 3 == 0) grouped.add('.');
      grouped.add(intChars[i]);
    }
    final intStr = grouped.reversed.join();
    return parts.length > 1 && parts[1].isNotEmpty ? '$intStr,${parts[1]}' : intStr;
  }

  void _onPadPress(String key) {
    setState(() {
      if (key == 'AC') {
        _amountInput = '0';
      } else if (key == '⌫') {
        if (_amountInput.length <= 1) {
          _amountInput = '0';
        } else {
          _amountInput = _amountInput.substring(0, _amountInput.length - 1);
        }
      } else if (key == ',') {
        if (!_amountInput.contains(',')) {
          _amountInput = '$_amountInput,';
        }
      } else {
        if (_amountInput == '0') {
          _amountInput = key == '00' ? '0' : key;
        } else {
          _amountInput += key;
        }
      }
    });
  }

  Future<void> _pickCurrency({required bool isFrom}) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) {
        return ListView(
          children: _currencyNames.entries.map((e) {
            return ListTile(
              title: Text('${e.value} ${e.key}'),
              onTap: () => Navigator.pop(ctx, e.key),
            );
          }).toList(),
        );
      },
    );
    if (selected != null) {
      setState(() {
        if (isFrom) {
          _fromCode = selected;
        } else {
          _toCode = selected;
        }
      });
    }
  }

  Widget _buildExchangeKey(
    String label, {
    required VoidCallback onTap,
    Color? bgColor,
    Color? textColor,
    int rowSpan = 1,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: rowSpan == 2 ? 128 : 58,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: bgColor ?? const Color(0xFFF3F4F6),
              foregroundColor: textColor ?? const Color(0xFF111827),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              label,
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
    final converted = _convertedValue();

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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.chevron_left, size: 28),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Nilai tukar',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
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
                        onTap: () => _pickCurrency(isFrom: true),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${_currencyNames[_fromCode]} ',
                                  style: const TextStyle(fontSize: 16, color: Color(0xFF374151)),
                                ),
                                Text(
                                  _fromCode,
                                  style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                                ),
                              ],
                            ),
                            const Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _amountInput,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const Divider(height: 28),
                      InkWell(
                        onTap: () => _pickCurrency(isFrom: false),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${_currencyNames[_toCode]} ',
                                  style: const TextStyle(fontSize: 16, color: Color(0xFF374151)),
                                ),
                                Text(
                                  _toCode,
                                  style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                                ),
                              ],
                            ),
                            const Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _formatRateNumber(converted, maxDecimals: 4),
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
                      Row(
                        children: [
                          _buildExchangeKey('AC', onTap: () => _onPadPress('AC'), textColor: opFg),
                          _buildExchangeKey('⌫', onTap: () => _onPadPress('⌫'), textColor: opFg),
                          _buildExchangeKey('×', onTap: () => _onPadPress('00'), bgColor: opBg, textColor: opFg),
                          _buildExchangeKey('÷', onTap: () {}, bgColor: opBg, textColor: opFg),
                        ],
                      ),
                      Row(
                        children: [
                          _buildExchangeKey('7', onTap: () => _onPadPress('7')),
                          _buildExchangeKey('8', onTap: () => _onPadPress('8')),
                          _buildExchangeKey('9', onTap: () => _onPadPress('9')),
                          _buildExchangeKey('-', onTap: () {}, bgColor: opBg, textColor: opFg),
                        ],
                      ),
                      Row(
                        children: [
                          _buildExchangeKey('4', onTap: () => _onPadPress('4')),
                          _buildExchangeKey('5', onTap: () => _onPadPress('5')),
                          _buildExchangeKey('6', onTap: () => _onPadPress('6')),
                          _buildExchangeKey('+', onTap: () {}, bgColor: opBg, textColor: opFg),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    _buildExchangeKey('1', onTap: () => _onPadPress('1')),
                                    _buildExchangeKey('2', onTap: () => _onPadPress('2')),
                                    _buildExchangeKey('3', onTap: () => _onPadPress('3')),
                                  ],
                                ),
                                Row(
                                  children: [
                                    _buildExchangeKey('00', onTap: () => _onPadPress('00')),
                                    _buildExchangeKey('0', onTap: () => _onPadPress('0')),
                                    _buildExchangeKey(',', onTap: () => _onPadPress(',')),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _buildExchangeKey(
                            '=',
                            onTap: () => setState(() {}),
                            bgColor: opFg,
                            textColor: Colors.white,
                            rowSpan: 2,
                          ),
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
