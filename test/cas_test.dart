import 'support/fake_link.dart';

import 'package:test/test.dart';

import 'package:yarsoft_scales/yarsoft_scales.dart';

void main() {
  test('CAS DC2 three blocks', () async {
    List<int> block(String s) => [
      2,
      ...s.codeUnits,
      s.codeUnits.reduce((a, b) => a ^ b),
      3,
    ];
    final b = [
      1,
      ...block('00010.00'),
      ...block('S 01.250kg'),
      ...block('00012.50'),
      4,
    ];
    final link = Fake([
      [6],
      b,
    ]);
    final r = await Scales(ScaleDriver(Profile.vn2), link).read(Measure.priced);
    expect(link.sent.last, [18]);
    expect(r.kg, 1.25);
    expect(r.price, 1000);
    expect(r.total, 1250);
  });
  test('CAS AD fragmented handshake + BCC', () async {
    final payload = 'S 01.250kg'.codeUnits;
    final b = [1, 2, ...payload, payload.reduce((a, b) => a ^ b), 3, 4];
    final link = Fake([
      [6],
      b.sublist(0, 5),
      b.sublist(5),
    ]);
    final s = Scales(ScaleDriver(Profile.cas), link);
    expect((await s.read()).kg, 1.25);
    expect(link.sent, [
      [5],
      [17],
    ]);
    b[12] ^= 1;
    expect(() => s.driver.decode(b), throwsFormatException);
    await expectLater(s.zero(), throwsUnsupportedError);
  });
  test('PLU ranges, Ukrainian, check sum, error reply', () async {
    expect(() => Plu(0, 'A', 1), throwsRangeError);
    final x = Plu(16, 'Їжа', 3200);
    final packet = x.encode();
    expect(packet, contains(175));
    expect(packet.skip(packet.indexOf(58) + 1).reduce((a, b) => a ^ b), 0);
    final link = Fake(['W02:001\n'.codeUnits, packet, 'W02E:FE\n'.codeUnits]);
    final s = Scales(ScaleDriver(Profile.cl), link);
    await s.writePlu(x);
    expect(await s.readPlu(1, 16), isNotEmpty);
    expect(String.fromCharCodes(link.sent.last), 'R13F01000010,0\n');
    await expectLater(s.writePlu(x), throwsFormatException);
    expect(s.connected, false);
  });
}
