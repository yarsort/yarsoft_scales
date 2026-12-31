import 'dart:async';

import 'support/fake_link.dart';

import 'package:test/test.dart';

import 'package:yarsoft_scales/yarsoft_scales.dart';

void main() {
  test('Timeout closes channel', () async {
    final s = Scales(
      ScaleDriver(Profile.vta),
      Fake([]),
      timeout: const Duration(milliseconds: 50),
    );
    await expectLater(s.read(), throwsA(isA<TimeoutException>()));
    expect(s.connected, false);
  });
}
