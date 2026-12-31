import 'support/fake_link.dart';

import 'package:test/test.dart';

import 'package:yarsoft_scales/yarsoft_scales.dart';

void main() {
  test('TWP fragmented net and tare', () async {
    final link = Fake([
      'R01W-2.'.codeUnits,
      '30\r\n'.codeUnits,
      'R01T1.00\r\n'.codeUnits,
    ]);
    final s = Scales(ScaleDriver(Profile.twp), link);
    expect((await s.read()).kg, -2.30);
    expect((await s.read(Measure.tare)).kg, 1);
    expect(String.fromCharCodes(link.sent.last), 'G01T\r\n');
  });
}
