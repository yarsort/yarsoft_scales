part of '../../yarsoft_scales.dart';

/// Select the firmware's active protocol, not just its model name.
enum Profile {
  vta('Промприлад · ВТА-60 / ВН · 0'),
  stream('Промприлад · ВТА-60 / ВН · 1'),
  vta2('Промприлад · ВТА-60 П-7 · 2 (8E1)'),
  ac0('Промприлад · ВТА-60 6-АС-С · 0'),
  ac1('Промприлад · ВТА-60 6-АС-С · 1'),
  vn5('Промприлад · ВН · 5 (Штрих-5)'),
  vn6('Промприлад · ВН · 6 (Штрих-6)'),
  vn7('Промприлад · ВН · 7'),
  vn8('Промприлад · ВН · 8'),
  vtdRs('Дніпровес · ВТД РС'),
  casDialog('CAS · Dialog 06 (ECR 12)'),
  cas('CAS AD / AP / ER · AD (RS-PC)'),
  vn2('Промприлад · ВН · 2 (CAS)'),
  vn3('Промприлад · ВН · 3 (подія)'),
  vn4('Промприлад · ВН · 4 (ASCII)'),
  twp('Техноваги · TWP-25 · символьний'),
  cl('CAS CL5000 · PLU (експеримент.)');

  final String title;
  const Profile(this.title);

  /// Binary protocols use unpacked digits, least significant first.
  bool get binaryPrice =>
      const {vta2, ac0, ac1, vn5, vn6, vn7, vn8, vtdRs}.contains(this);
  bool get supportsPrice => binaryPrice || this == casDialog;
  bool get priceInRequest => this == vn5 || this == vn6;
  int get maxPriceMinor => !supportsPrice
      ? 0
      : const {ac1, vn5, vn8}.contains(this)
      ? 99999
      : 999999;
  int? get fixedBaud => this == casDialog
      ? 9600
      : binaryPrice && this != vta2
      ? 4800
      : null;
  String get framing => this == casDialog
      ? '7O1'
      : binaryPrice
      ? '8E1'
      : '8N1';
  bool get passive => [stream, vn3, vn4].contains(this);
  bool get addressed => [stream, vta, twp].contains(this);
  bool get keys => this == vta || this == stream;
}

enum Measure { net, gross, tare, priced }
