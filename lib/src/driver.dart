part of '../yarsoft_scales.dart';

/// Stateless packet API. Address is binary for VIS and decimal text for TWP.
/// Decimals apply only to the P-7 binary response.
class ScaleDriver {
  final Profile profile;
  final int address, decimals;
  ScaleDriver(this.profile, {this.address = 1, this.decimals = 3}) {
    RangeError.checkValueInInterval(address, 0, 99);
    RangeError.checkValueInInterval(decimals, 0, 3);
  }
  String get id => address.toString().padLeft(2, '0');

  late final _Protocol _protocol = switch (profile) {
    Profile.vta || Profile.stream => _Vis(address, profile.passive),
    Profile.casDialog => _Dialog06(),
    Profile.vta2 ||
    Profile.vn5 ||
    Profile.vn6 ||
    Profile.vn7 ||
    Profile.vn8 ||
    Profile.vtdRs ||
    Profile.ac0 ||
    Profile.ac1 => _DigitScale(profile, decimals),
    Profile.cas || Profile.vn2 || Profile.vn3 => _CasAd(profile.passive),
    Profile.vn4 => _VnAscii(),
    Profile.twp => _Twp(id),
    Profile.cl => _LabelOnly(),
  };

  /// Empty requests denote unsolicited frames. CAS negotiation runs in Scales.
  List<int> request([Measure mode = Measure.net]) {
    if (mode == Measure.priced &&
        profile != Profile.cas &&
        !profile.supportsPrice &&
        profile != Profile.vn2) {
      throw UnsupportedError('DC2');
    }
    if ((mode == Measure.gross || mode == Measure.tare) &&
        profile != Profile.twp) {
      throw UnsupportedError('Лише поточна маса');
    }
    return _protocol.request(mode);
  }

  List<int> tare() => _protocol.tare();
  List<int> zero() => _protocol.zero();
  List<int> price(int minor) => _protocol.price(minor);

  /// Decode one complete frame. Throws FormatException on invalid data.
  Reading decode(List<int> b, [Measure mode = Measure.net]) {
    if (mode != Measure.net) request(mode);
    return _protocol.decode(b, mode);
  }
}
