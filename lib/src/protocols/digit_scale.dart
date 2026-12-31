part of '../../yarsoft_scales.dart';

/// Promprylad and VTD RS. These profiles share the digit order, but not
/// the request length or the semantics of command 02.
class _DigitScale extends _Protocol {
  final Profile profile;
  final int decimals;
  _DigitScale(this.profile, this.decimals);
  int get priceDigits => profile.maxPriceMinor == 99999 ? 5 : 6;
  @override
  int length(List<int> buffer, Measure mode) => 12 + priceDigits;
  @override
  List<int> request(Measure mode) => [
    0,
    0,
    3,
    if (profile.priceInRequest) ...List.filled(priceDigits, 0),
  ];
  @override
  List<int> tare() => [0, 0, 1];
  @override
  List<int> price(int minor) {
    RangeError.checkValueInInterval(minor, 0, profile.maxPriceMinor);
    // VN8 and AC1 omit the leading zero only in the reply.
    return [
      0,
      0,
      2,
      ...List.generate(profile == Profile.vn5 ? 5 : 6, (_) {
        final digit = minor % 10;
        minor ~/= 10;
        return digit;
      }),
    ];
  }

  @override
  Reading decode(List<int> b, Measure mode) {
    if (b.length != length(b, mode) || b.any((v) => v < 0 || v > 9)) throw bad;
    int value(int start, int count) =>
        b.sublist(start, start + count).reversed.fold(0, (a, n) => 10 * a + n);
    return Reading(
      value(0, 6) / [1, 10, 100, 1000][decimals],
      true,
      price: value(6, priceDigits),
      total: value(6 + priceDigits, 6),
    );
  }
}
