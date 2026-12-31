part of '../../../yarsoft_scales.dart';

List<int> _cp1251(String name) {
  const extra = {
    'І': 178,
    'і': 179,
    'Ї': 175,
    'ї': 191,
    'Є': 170,
    'є': 186,
    'Ґ': 165,
    'ґ': 180,
    '’': 146,
    '№': 185,
    'Ё': 168,
    'ё': 184,
  };
  return name.runes.map((c) {
    if (c >= 32 && c < 127) return c;
    if (c >= 1040 && c <= 1103) return c - 848;
    return extra[String.fromCharCode(c)] ??
        (throw FormatException(
          'Символ поза Windows-1251: ${String.fromCharCode(c)}',
        ));
  }).toList();
}
