# YarSoft Scales

[English](README.md) · [Українська](README.uk.md) · [YarSoft](https://yarsoft.com.ua/) · [Changelog](CHANGELOG.md) · [MIT](LICENSE)

Read retail scales over serial or TCP on Windows. Stream measurements, send unit prices on supported profiles and exchange PLUs with CAS CL5000 using the experimental client.

## Installation

Windows · Dart `>=3.13.5 <4.0.0` · Flutter optional

```sh
dart pub add yarsoft_scales
```

For Flutter projects use `flutter pub add yarsoft_scales`. The library runs without Flutter.

## Protocols and drivers

Match the profile to the firmware mode. The serial transport uses Win32 FFI. Install the USB adapter driver if needed and verify that Windows assigns a COM port. Opening a port does not confirm protocol compatibility.

| Device | `Profile` | Operations | Send unit price |
|---|---|---|---|
| Promprylad VTA-60 / VN 0, 1 | `vta`, `stream` | Poll or stream, tare, zero | No |
| VTA-60 P-7 mode 2 | `vta2` | Weight, price, total, tare · 8E1 | Yes |
| VN 5, 6 | `vn5`, `vn6` | Price in weighing request · 4800 8E1 | Yes |
| VN 7, 8 / VTA-60 6-AC-C / Dniproves VTD RS | `vn7`, `vn8`, `ac0`, `ac1`, `vtdRs` | Separate price command · 4800 8E1 | Yes |
| CAS Dialog 06 / ECR 12 | `casDialog` | Weight, ACK, status · 9600 7O1 | Yes |
| CAS AD, compatible AP/ER, VN 2 | `cas`, `vn2` | DC1 weight, optional DC2 price and total | No |
| VN 3, 4 | `vn3`, `vn4` | Passive CAS or ASCII frames | No |
| Technowagy TWP-25 | `twp` | Net, gross, tare. Stability unknown | No |
| CAS CL5000 | `cl` | Experimental TCP catalog exchange | PLU only |

## Read a stable weight

Set the port, speed and address to match the scale. For TCP use `Scales.connect(driver, host, port, tcp: true)`. Await each operation before starting the next one. Reconnect after a timeout.

```dart
import 'package:yarsoft_scales/yarsoft_scales.dart';

Future<void> main() async {
  final driver = ScaleDriver(Profile.vta, address: 1);
  final scales = await Scales.connect(driver, 'COM3', 9600);
  try {
    final reading = await scales.read();
    if (reading.stable != true || reading.kg <= 0) {
      throw StateError('Positive stable weight required');
    }
    print(reading.kg);
  } finally {
    scales.close();
  }
}
```

Use `scales.watch()` for continuous measurements. The example rejects unknown stability, including TWP-25 readings. Verify readings with a known load before use.

## Send a unit price

The following function changes the active price. Pass `1234` for UAH 12.34/kg. Check the returned price before accepting the weight.

```dart
import 'package:yarsoft_scales/yarsoft_scales.dart';

Future<Reading> weighAtPrice(Scales scales, int minor) async {
  final profile = scales.driver.profile;
  if (!profile.supportsPrice) throw UnsupportedError(profile.name);
  RangeError.checkValueInInterval(minor, 0, profile.maxPriceMinor);
  final reading = await scales.readWithPrice(minor);
  if (reading.price != minor || reading.stable != true || reading.kg <= 0) {
    throw StateError('Check price and weight');
  }
  return reading;
}
```

## CAS CL5000

Back up the catalog first. The tester accepts tab-separated rows without headers. Supply department, PLU, name and price, then optionally item code, label ID, barcode format ID and shelf life in days. Use existing templates and a Windows-1251 name up to 40 bytes.

`readPlu` returns raw fields. `writePlu` waits for a success reply. After an interruption, check the last item before retrying. Verify a test label on the scale. Remote printing, layout editing and PLU deletion are unavailable.

[Example](example/yarsoft_scales_example.dart) · [Protocol reference](doc/protocols.md) · [Integration](doc/integration.md) · [CL5000 client](lib/src/protocols/cas/cl5000.dart)

Run `dart tool/check_protocols.dart` for offline frame tests. The full suite also requires local TCP loopback.

## Testing and support

[GitHub](https://github.com/yarsort/yarsoft_scales) · [Issues](https://github.com/yarsort/yarsoft_scales/issues) · [Windows tester](https://github.com/yarsort/yarsoft_scales/tree/master/example/tester)

These links require repository access while the repository is private. The Flutter tester is excluded from the pub.dev package. From the repository root, run the following commands with Flutter for Windows installed.

```sh
dart analyze lib
dart test
cd example/tester
flutter pub get
flutter run -d windows
```

Automated tests use simulated devices. Verify the actual model and firmware before deployment. When reporting an issue, include the package version, protocol and connection type. Remove sensitive data from logs.

## License

[MIT](LICENSE) © 2026 YarSoft. Vendor drivers and SDKs are supplied separately under their own terms.
