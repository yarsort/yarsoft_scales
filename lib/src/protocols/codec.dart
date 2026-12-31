part of '../../yarsoft_scales.dart';

const bad = FormatException('Невірний пакет ваг');
int _xor(Iterable<int> data) => data.fold(0, (a, b) => a ^ b);
double _number(String value) {
  final s = value.trim();
  if (!RegExp(r'^-?\d+([.,]\d+)?$').hasMatch(s)) {
    throw const FormatException('Некоректна маса');
  }
  return double.parse(s.replaceAll(',', '.'));
}

String _hex(int n, int width) =>
    n.toRadixString(16).toUpperCase().padLeft(width, '0');
