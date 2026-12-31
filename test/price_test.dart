import 'package:test/test.dart';
import 'package:yarsoft_scales/yarsoft_scales.dart';

import 'support/fake_link.dart';

void main() {
  final casFrame = '\x0202\x1b3\x1b01250\x1b001234\x1b001543\x03'.codeUnits;
  test('Dialog 06: price, ACK, fragmented metric record', () async {
    final fake = Fake([
      [6],
      casFrame.sublist(0, 8),
      casFrame.sublist(8),
    ]);
    final scales = Scales(ScaleDriver(Profile.casDialog), fake);
    final r = await scales.readWithPrice(1234);
    expect(fake.sent, [
      '\x04\x0201\x1b001234\x03'.codeUnits,
      [4, 5],
    ]);
    expect((r.kg, r.price, r.total, r.stable), (1.25, 1234, 1543, true));
    expect(Profile.casDialog.framing, '7O1');
    expect(Profile.casDialog.fixedBaud, 9600);
  });
  test('Dialog 06: rejected price requests status without weighing', () async {
    final fake = Fake([
      [21],
      '\x0209\x1b11\x03'.codeUnits,
    ]);
    final s = Scales(ScaleDriver(Profile.casDialog), fake);
    await expectLater(s.readWithPrice(1234), throwsFormatException);
    expect(fake.sent.last, [4, 2, 48, 56, 3]);
    expect(fake.sent.length, 2);
    expect(s.connected, false);
  });
  test('Dialog 06: movement and later stable result on same channel', () async {
    final fake = Fake([
      [6],
      [21],
      '\x0209\x1b20\x03'.codeUnits,
      casFrame,
    ]);
    final s = Scales(ScaleDriver(Profile.casDialog), fake);
    expect((await s.readWithPrice(1234)).stable, false);
    expect((await s.read()).price, 1234);
    expect(fake.sent.length, 4);
  });
  test('Reject non-kg, malformed digits and framing errors', () {
    final d = ScaleDriver(Profile.casDialog);
    for (final offset in [0, 4, 6, 11, 12, 18, 25]) {
      final b = casFrame.toList();
      b[offset] = 65;
      expect(() => d.decode(b), throwsFormatException);
    }
  });
  for (final p in [
    Profile.vn5,
    Profile.vn6,
    Profile.vn7,
    Profile.vn8,
    Profile.ac0,
    Profile.ac1,
    Profile.vtdRs,
    Profile.vta2,
  ]) {
    test('Price round trip ${p.name}', () async {
      final short = [Profile.vn5, Profile.vn8, Profile.ac1].contains(p);
      final combined = [Profile.vn5, Profile.vn6].contains(p);
      final price = [4, 3, 2, 1, 0, if (!short) 0];
      final reply = [0, 5, 2, 1, 0, 0, ...price, 3, 4, 5, 1, 0, 0];
      final fake = Fake([reply]);
      final d = ScaleDriver(p);
      final s = Scales(d, fake);
      final r = await s.readWithPrice(1234);
      expect((r.kg, r.price, r.total), (1.25, 1234, 1543));
      expect(fake.sent, [
        [0, 0, 2, 4, 3, 2, 1, 0, if (p != Profile.vn5) 0],
        if (!combined) [0, 0, 3],
      ]);
      expect(d.request(), [
        0,
        0,
        3,
        if (combined) ...List.filled(price.length, 0),
      ]);
      expect(() => d.price(short ? 100000 : 1000000), throwsRangeError);
      expect(d.price(short ? 99999 : 999999), isNotEmpty);
      expect(p.framing, '8E1');
    });
  }
  test('AD, VN2 and PLU-only profiles do not receive price commands', () {
    for (final p in [
      Profile.cas,
      Profile.vn2,
      Profile.cl,
      Profile.twp,
      Profile.stream,
      Profile.vta,
      Profile.vn3,
      Profile.vn4,
    ]) {
      expect(p.supportsPrice, false);
      expect(() => ScaleDriver(p).price(1234), throwsUnsupportedError);
    }
  });
}
