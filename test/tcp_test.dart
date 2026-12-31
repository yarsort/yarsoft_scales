import 'dart:io';

import 'package:test/test.dart';

import 'package:yarsoft_scales/yarsoft_scales.dart';

void main() {
  test('Техноваги TCP loopback', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final incoming = server.first;
    final s = await Scales.connect(
      ScaleDriver(Profile.twp),
      '127.0.0.1',
      server.port,
      tcp: true,
    );
    final peer = await incoming;
    try {
      final future = s.read(Measure.gross);
      expect(String.fromCharCodes(await peer.first), 'G01B\r\n');
      peer.add('R01B23.45\r\n'.codeUnits);
      final r = await future;
      expect(r.kg, 23.45);
      expect(r.stable, isNull);
    } finally {
      s.close();
      peer.destroy();
      await server.close();
    }
  });
}
