# YarSoft Scales

[Українська](README.uk.md) · [Protocol reference](doc/protocols.md) · [MIT license](LICENSE)

A Windows Dart library for retail scales and a separate Flutter workstation. Use the library without starting the UI. Serial connections use Win32 FFI. USB adapters must expose a COM port.

## Install

Requires Windows and Dart 3.13.5 or later in the 3.x series. From your application directory, run `dart pub add yarsoft_scales` or `flutter pub add yarsoft_scales`. The library has no Flutter dependency.

## Supported devices

The standalone application lives in `example/tester` in the source checkout and is excluded from the published package. Run the following commands there. Use Flutter for Windows with Dart 3.13.5 or later in the 3.x series. Run `flutter pub get`, then `flutter run -d windows`. Select the protocol enabled in the scale firmware, match address and baud rate or TCP endpoint, connect and request a reading. Opening a channel alone does not verify the model.

| Profile | Operations |
|---|---|
| Promprylad VTA-60 / VN 0 and 1 | Addressed polling or streaming, tare, zero and status flags |
| CAS ECR type 12 / Dialog 06 | Active unit price, ACK and status, kg and two-decimal prices, 9600 7O1 |
| VN 5–8, VTA-60 6-AC-C modes 0/1, Dniproves VTD RS | Price and weight, 4800 8E1 |
| VTA-60 P-7 mode 2 | 8E1, weight, unit price and total, tare and price setting |
| CAS AD, compatible AP/ER, VN 2 | DC1 weight, optional DC2 price and total |
| VN 3 and 4 | Passive events using CAS or ASCII frames |
| Technowagy TWP-25 | Net, gross and tare mass. Stability unknown |
| CAS CL5000 | Experimental PLU exchange over TCP |

## Integrate

Import `package:yarsoft_scales/yarsoft_scales.dart`. See the [working example](example/yarsoft_scales_example.dart). Serialize operations and close the session in a finally block. Reconnect after a timeout. Confirm device readings against a known load before accepting a sale.

```dart
import 'package:yarsoft_scales/yarsoft_scales.dart';

Future<double> weigh(String port, int address) async {
  final scales = await Scales.connect(
    ScaleDriver(Profile.vta, address: address), port, 9600,
  );
  try {
    final reading = await scales.read();
    if (reading.stable != true || reading.kg <= 0) {
      throw StateError('Positive stable weight required');
    }
    return reading.kg;
  } finally {
    scales.close();
  }
}
```

Run `dart test` from the package root and `flutter test` from the tester directory for protocol and widget tests. TCP loopback is required. Synthetic frames do not certify firmware compatibility.


## Active unit price

Check `scales.driver.profile.supportsPrice` and `maxPriceMinor` before calling `await scales.readWithPrice(1234)`. This sends 12.34 per kg. Require a stable, positive reading and compare the returned price with 1234. VN 5/6 return the weight in the same exchange. For CAS, select Dialog 06 only on firmware that supports changing the active price. AD mode reads price data only.

## Label scales

Back up the device catalog before writing. Paste tab-separated rows without headers in this order - department, PLU, name, price, item code, label ID, barcode format ID, shelf life in days. The last four fields are optional. The UI converts prices to minor units. Use existing template IDs and a Windows-1251 name of up to 40 bytes.

The [CL5000 client](lib/src/protocols/cas/cl5000.dart) returns raw field blocks on read. Writes require confirmation. Check the last item on the device before retrying an interrupted batch. Verify encoding, decimal placement and a printed barcode on a test PLU. Printing is initiated on the scale. Layout editing, remote print and PLU deletion are unavailable.

## Source layout

[Session](lib/src/session.dart) handles deadlines and buffering. [Driver](lib/src/driver.dart) selects a codec. [Transports](lib/src/transports) hold serial and TCP implementations. The separate workstation holds the UI. Run `dart tool/check_protocols.dart` for offline frame tests.

