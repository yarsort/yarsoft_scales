part of '../../../yarsoft_scales.dart';

class _LabelOnly extends _Protocol {
  @override
  List<int> request(Measure mode) => throw UnsupportedError('Профіль для PLU');
  @override
  int length(List<int> buffer, Measure mode) => throw UnsupportedError('PLU');
  @override
  Reading decode(List<int> b, Measure mode) => throw UnsupportedError('PLU');
}

/// Experimental CL5000 network operations. Never retries a write automatically.
extension Labels on Scales {
  void _check() {
    if (driver.profile != Profile.cl) {
      throw UnsupportedError('Потрібен профіль CAS CL5000');
    }
  }

  /// Write one PLU and require an explicit success reply.
  Future<void> writePlu(Plu plu) => _run(() async {
    _check();
    await _send(plu.encode());
    final reply = String.fromCharCodes(await _receive((b) => b.indexOf(10) + 1))
        .trim();
    if (!['W02:001', 'W02O', 'W02O:001'].contains(reply)) {
      throw FormatException('Запис не підтверджено: $reply');
    }
  });

  /// Read raw field blocks after validating the response checksum.
  Future<List<int>> readPlu(int department, int number) => _run(() async {
    _check();
    RangeError.checkValueInInterval(department, 1, 99);
    RangeError.checkValueInInterval(number, 1, 999999);
    await _send('R13F${_hex(department, 2)}${_hex(number, 6)},0\n'.codeUnits);
    final packet = await _receive((b) {
      final i = b.indexOf(58);
      if (i < 0) return 0;
      final header = String.fromCharCodes(b, 0, i);
      if (!header.startsWith('W02A')) return b.indexOf(10) + 1;
      return i + 2 + int.parse(header.split('L').last, radix: 16);
    });
    final i = packet.indexOf(58);
    if (!String.fromCharCodes(packet, 0, i).startsWith('W02A') ||
        _xor(packet.skip(i + 1)) != 0) {
      throw const FormatException('PLU відсутній або помилка BCC');
    }
    return packet.sublist(i + 1, packet.length - 1);
  });
}
