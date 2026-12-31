part of '../../../yarsoft_scales.dart';

/// ВТА-60 / ВН, протоколи 0 і 1. Адреса передається одним байтом.
class _Vis extends _Protocol {
  final int address;
  @override
  final bool latest;
  _Vis(this.address, this.latest);
  @override
  int get start => 0x3c;
  @override
  int length(List<int> buffer, Measure mode) => 10;
  List<int> _key(int k) => [start, address, k, 0x3e];
  @override
  List<int> request(Measure mode) => latest ? [] : _key(0x21);
  @override
  List<int> tare() => _key(0x54);
  // The manual specifies 4F hex for the zero key.
  @override
  List<int> zero() => _key(0x4f);
  @override
  Reading decode(List<int> b, Measure mode) {
    if (b.length != 10 || b[0] != 60 || b[1] != address || b[9] != 62) {
      throw bad;
    }
    final s = b[8], digits = String.fromCharCodes(b, 2, 8).trim();
    if (!RegExp(r'^\d+$').hasMatch(digits)) throw bad;
    return Reading(
      int.parse(digits) * (s & 32 == 0 ? 1 : -1) / [1, 10, 100, 1000][s & 3],
      s & 4 != 0,
      zero: s & 8 != 0,
      tare: s & 16 != 0,
    );
  }
}
