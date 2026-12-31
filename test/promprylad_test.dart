import 'support/fake_link.dart';

import 'package:test/test.dart';

import 'package:yarsoft_scales/yarsoft_scales.dart';

void main() {
  test('Stream uses latest complete frame', () async {
    final link = Fake([
      [
        0,
        60,
        1,
        ...'000100'.codeUnits,
        7,
        62,
        60,
        1,
        ...'000200'.codeUnits,
        3,
        62,
      ],
    ]);
    final r = await Scales(ScaleDriver(Profile.stream), link).read();
    expect(r.kg, 0.2);
    expect(r.stable, false);
    expect(link.sent, isEmpty);
  });
  test('ВТА-60, знак, стабільність, тара, адреса', () {
    final d = ScaleDriver(Profile.vta, address: 3);
    expect(d.request(), [60, 3, 33, 62]);
    expect(d.zero(), [60, 3, 79, 62]);
    expect(d.tare(), [60, 3, 84, 62]);
    final b = [60, 3, ...'  1234'.codeUnits, 55, 62];
    final r = d.decode(b);
    expect(r.kg, -1.234);
    expect(r.stable, true);
    expect(r.tare, true);
    b[1] = 2;
    expect(() => d.decode(b), throwsFormatException);
  });
  test('ВТА-60 П-7: число молодшим розрядом вперед', () {
    final d = ScaleDriver(Profile.vta2);
    expect(d.price(1234), [0, 0, 2, 4, 3, 2, 1, 0, 0]);
    expect(d.decode([4, 3, 2, 1, 0, 0, ...List.filled(12, 0)]).kg, 1.234);
    expect(() => d.price(-1), throwsRangeError);
  });
  test('ВН 4 two events', () async {
    final s = Scales(
      ScaleDriver(Profile.vn4),
      Fake(['  1.250\r\n  0.150\r\n'.codeUnits]),
    );
    expect((await s.read()).kg, 1.25);
    expect((await s.read()).kg, 0.15);
  });
}
