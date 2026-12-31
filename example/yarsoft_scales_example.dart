import 'dart:io';

import 'package:yarsoft_scales/yarsoft_scales.dart';

/// dart example/yarsoft_scales_example.dart COM3 9600 1
Future<void> main(List<String> args) async {
  if (args.length != 3) {
    throw ArgumentError('Expected COM port, baud rate and device address');
  }
  final driver = ScaleDriver(Profile.vta, address: int.parse(args[2]));
  final scales = await Scales.connect(driver, args[0], int.parse(args[1]));
  try {
    final result = await scales.read();
    if (result.stable != true || result.kg <= 0) {
      throw StateError('Expected a stable positive weight');
    }
    stdout.writeln('${result.kg} kg');
  } finally {
    scales.close();
  }
}
