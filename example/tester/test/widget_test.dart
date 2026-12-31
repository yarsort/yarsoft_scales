import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yarsoft_scales_tester/main.dart';
import 'package:yarsoft_scales/yarsoft_scales.dart';

void main() {
  testWidgets('Station, compact and wide', (t) async {
    await t.pumpWidget(const ScalesApp());
    expect(find.text('YarSoft Scales'), findsOneWidget);
    await t.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpAndSettle();
    await t.tap(find.byType(DropdownButton<Profile>));
    await t.pumpAndSettle();
    await t.tap(find.text(Profile.cl.title).last);
    await t.pumpAndSettle();
    expect(find.text('Вставити з Excel'), findsOneWidget);
  });
}
