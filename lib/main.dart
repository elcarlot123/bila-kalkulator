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
      title: 'Kalkulator APK',
      home: const HalamanKalkulator(),
    );
  }
}

class HalamanKalkulator extends StatefulWidget {
  const HalamanKalkulator({super.key});

  @override
  State<HalamanKalkulator> createState() => _HalamanKalkulatorState();
}

class _HalamanKalkulatorState extends State<HalamanKalkulator> {
  String tampilan = '0';
  double? angkaPertama;
  String? operatorDipilih;

  String formatHasil(double nilai) {
    if (nilai % 1 == 0) {
      return nilai.toInt().toString();
    }
    return nilai.toString();
  }

  void tekanAngka(String angka) {
    setState(() {
      if (tampilan == '0' || tampilan == 'Error') {
        tampilan = angka;
      } else {
        tampilan += angka;
      }
    });
  }

  void hapusSatuDigit() {
    setState(() {
      if (tampilan == 'Error' || tampilan.length <= 1) {
        tampilan = '0';
      } else {
        tampilan = tampilan.substring(0, tampilan.length - 1);
      }
    });
  }

  void pilihOperator(String op) {
    setState(() {
      if (tampilan != 'Error') {
        angkaPertama = double.tryParse(tampilan);
        operatorDipilih = op;
        tampilan = '0';
      }
    });
  }

  void hitungHasil() {
    final angkaKedua = double.tryParse(tampilan);
    if (angkaPertama == null || operatorDipilih == null || angkaKedua == null) {
      return;
    }

    double hasil = 0;
    if (operatorDipilih == '+') {
      hasil = angkaPertama! + angkaKedua;
    } else if (operatorDipilih == '-') {
      hasil = angkaPertama! - angkaKedua;
    } else if (operatorDipilih == '×') {
      hasil = angkaPertama! * angkaKedua;
    } else if (operatorDipilih == '÷') {
      if (angkaKedua == 0) {
        setState(() {
          tampilan = 'Error';
          angkaPertama = null;
          operatorDipilih = null;
        });
        return;
      }
      hasil = angkaPertama! / angkaKedua;
    }

    setState(() {
      tampilan = formatHasil(hasil);
      angkaPertama = null;
      operatorDipilih = null;
    });
  }

  void hapusSemua() {
    setState(() {
      tampilan = '0';
      angkaPertama = null;
      operatorDipilih = null;
    });
  }

  Widget tombol(String label, VoidCallback aksi) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          onPressed: aksi,
          child: Text(label, style: const TextStyle(fontSize: 20)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator APK')),
      body: Column(
        children: [
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(20),
            child: Text(tampilan, style: const TextStyle(fontSize: 36)),
          ),
          Row(children: [
            tombol('7', () => tekanAngka('7')),
            tombol('8', () => tekanAngka('8')),
            tombol('9', () => tekanAngka('9')),
            tombol('÷', () => pilihOperator('÷')),
          ]),
          Row(children: [
            tombol('4', () => tekanAngka('4')),
            tombol('5', () => tekanAngka('5')),
            tombol('6', () => tekanAngka('6')),
            tombol('×', () => pilihOperator('×')),
          ]),
          Row(children: [
            tombol('1', () => tekanAngka('1')),
            tombol('2', () => tekanAngka('2')),
            tombol('3', () => tekanAngka('3')),
            tombol('-', () => pilihOperator('-')),
          ]),
          Row(children: [
            tombol('C', hapusSemua),
            tombol('⌫', hapusSatuDigit),
            tombol('0', () => tekanAngka('0')),
            tombol('+', () => pilihOperator('+')),
          ]),
          Row(children: [
            tombol('=', hitungHasil),
          ]),
        ],
      ),
    );
  }
}

