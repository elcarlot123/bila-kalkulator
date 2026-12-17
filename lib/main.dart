import 'package:flutter/material.dart';

void main() {
  runApp(const KalkulatorApp());
}

class KalkulatorApp extends StatelessWidget {
  const KalkulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kalkulator Dede',
      theme: ThemeData(useMaterial3: true),
      home: const KalkulatorPage(),
    );
  }
}

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({super.key});

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  String _output = '0';
  String _current = '';
  double? _num1;
  String? _op;

  void _onPressed(String label) {
    setState(() {
      if (label == 'C') {
        _output = '0';
        _current = '';
        _num1 = null;
        _op = null;
        return;
      }

      if (label == '⌫') {
        if (_current.isNotEmpty) {
          _current = _current.substring(0, _current.length - 1);
          _output = _current.isEmpty ? '0' : _current;
        }
        return;
      }

      if (['+', '-', '×', '÷'].contains(label)) {
        final val = double.tryParse(_current.isEmpty ? _output : _current);
        if (val != null) {
          _num1 = val;
          _op = label;
          _current = '';
        }
        return;
      }

      if (label == '=') {
        final val2 = double.tryParse(_current.isEmpty ? _output : _current);
        if (_num1 != null && _op != null && val2 != null) {
          double res = 0;
          if (_op == '+') res = _num1! + val2;
          if (_op == '-') res = _num1! - val2;
          if (_op == '×') res = _num1! * val2;
          if (_op == '÷') res = val2 == 0 ? double.nan : _num1! / val2;

          _output = res.isNaN
              ? 'Error'
              : (res == res.roundToDouble() ? res.toInt().toString() : res.toString());
          _current = _output == 'Error' ? '' : _output;
          _num1 = null;
          _op = null;
        }
        return;
      }

      if (_output == 'Error') {
        _current = '';
      }
      _current += label;
      _output = _current;
    });
  }

  Widget _buildButton(String label, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: SizedBox(
          height: 58,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.85),
              foregroundColor: Colors.black87,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: () => _onPressed(label),
            child: Text(
              label,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bg_tema.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF7F2FA), Color(0xFFEDE7F6)],
                  ),
                ),
              );
            },
          ),
          Container(color: Colors.white.withOpacity(0.35)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Kalkulator Dede',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                    child: Text(
                      _output,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w400),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [_buildButton('7'), _buildButton('8'), _buildButton('9'), _buildButton('÷')]),
                  Row(children: [_buildButton('4'), _buildButton('5'), _buildButton('6'), _buildButton('×')]),
                  Row(children: [_buildButton('1'), _buildButton('2'), _buildButton('3'), _buildButton('-')]),
                  Row(children: [_buildButton('C'), _buildButton('⌫'), _buildButton('0'), _buildButton('+')]),
                  Row(children: [_buildButton('=')]),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
