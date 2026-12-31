part of '../../../yarsoft_scales.dart';

/// CAS ECR type 12, Checkout-Dialogue 06, records 01, 02, 08 and 09.
/// Only the metric kg profile with a two-decimal unit price is accepted.
class _Dialog06 extends _Protocol {
  @override
  int length(List<int> buffer, Measure mode) =>
      buffer.isNotEmpty && buffer.first == 0x15 ? 1 : 26;
  @override
  List<int> request(Measure mode) => [4, 5];
  @override
  List<int> price(int minor) {
    RangeError.checkValueInInterval(minor, 0, 999999);
    return [4, 2, 48, 49, 27, ...minor.toString().padLeft(6, '0').codeUnits, 3];
  }

  Future<void> acknowledge(Scales channel) async {
    final reply = (await channel._receive((_) => 1)).single;
    if (reply == 6) return;
    if (reply == 0x15) {
      final code = await status(channel);
      throw FormatException('CAS не прийняли ціну · $code');
    }
    throw const FormatException('CAS не підтвердили ціну');
  }

  Future<String> status(Scales channel) async {
    await channel._send([4, 2, 48, 56, 3]);
    final b = await channel._receive((_) => 7);
    if (b[0] != 2 || b[1] != 48 || b[2] != 57 || b[3] != 27 || b[6] != 3) {
      throw bad;
    }
    final code = String.fromCharCodes(b, 4, 6);
    return switch (code) {
      '11' => '11 · Неправильна ціна',
      '31' => '31 · Від’ємна маса',
      '32' => '32 · Перевантаження',
      _ => code,
    };
  }

  @override
  Reading decode(List<int> b, Measure mode) {
    if (b.length != 26 ||
        b[0] != 2 ||
        b[1] != 48 ||
        b[2] != 50 ||
        b[25] != 3 ||
        [3, 5, 11, 18].any((i) => b[i] != 27)) {
      throw bad;
    }
    if (b[4] != 51 && b[4] != 3) {
      throw const FormatException('Виберіть кілограми на вагах CAS');
    }
    int digits(int offset, int count) {
      final data = b.sublist(offset, offset + count);
      if (data.any((v) => v < 48 || v > 57)) throw bad;
      return int.parse(String.fromCharCodes(data));
    }

    return Reading(
      digits(6, 5) / 1000,
      true,
      price: digits(12, 6),
      total: digits(19, 6),
    );
  }
}
