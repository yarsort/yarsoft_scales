part of '../../../yarsoft_scales.dart';

/// CAS AD and compatible ВН 2/3. ВН 3 sends DC1 events without ENQ.
class _CasAd extends _Protocol {
  final bool passive;
  _CasAd(this.passive);
  @override
  int? get start => passive ? 1 : null;
  @override
  Future<void> prepare(Scales channel) async {
    if (passive) return;
    await channel._send([0x05]);
    if ((await channel._receive((_) => 1)).single != 0x06) {
      throw const FormatException('CAS не підтвердили готовність');
    }
  }

  @override
  List<int> request(Measure mode) =>
      passive ? [] : [mode == Measure.priced ? 0x12 : 0x11];
  @override
  int length(List<int> buffer, Measure mode) =>
      mode == Measure.priced ? 37 : 15;
  @override
  Reading decode(List<int> b, Measure mode) {
    // DC2 wraps the DC1 mass block between two independently checked amounts.
    if (mode == Measure.priced) {
      if (b.length != 37 || b.first != 1 || b.last != 4) {
        throw const FormatException('DC2');
      }
      int amount(int i) {
        if (b[i] != 2 ||
            b[i + 10] != 3 ||
            _xor(b.skip(i + 1).take(8)) != b[i + 9]) {
          throw const FormatException('DC2 BCC');
        }
        final s = String.fromCharCodes(b, i + 1, i + 9).trim();
        if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(s)) {
          throw const FormatException('DC2 price');
        }
        return s.contains(RegExp('[.,]'))
            ? (_number(s) * 100).round()
            : int.parse(s);
      }

      final mass = decode([1, ...b.sublist(12, 25), 4], Measure.net);
      return Reading(mass.kg, mass.stable, price: amount(1), total: amount(25));
    }

    if (b.length != 15 ||
        b[0] != 1 ||
        b[1] != 2 ||
        b[13] != 3 ||
        b[14] != 4 ||
        _xor(b.skip(2).take(10)) != b[12]) {
      throw bad;
    }
    if (b[3] == 70) throw const FormatException('Перевантаження');
    if (![83, 85].contains(b[2]) ||
        ![32, 45, 43].contains(b[3]) ||
        String.fromCharCodes(b, 10, 12) != 'kg') {
      throw bad;
    }
    final kg = _number(String.fromCharCodes(b, 4, 10));
    if (kg < 0) throw bad;
    return Reading(b[3] == 45 ? -kg : kg, b[2] == 83);
  }
}
