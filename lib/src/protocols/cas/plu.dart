part of '../../../yarsoft_scales.dart';

/// Experimental CL5000 weight PLU, price in minor currency units.
class Plu {
  final int number, department, price, itemCode, label, barcode, days;
  final String name;
  Plu(
    this.number,
    this.name,
    this.price, {
    this.department = 1,
    this.itemCode = 0,
    this.label = 0,
    this.barcode = 0,
    this.days = 0,
  }) {
    RangeError.checkValueInInterval(number, 1, 999999);
    RangeError.checkValueInInterval(department, 1, 99);
    RangeError.checkValueInInterval(price, 1, 99999999);
    RangeError.checkValueInInterval(itemCode, 0, 999999);
    RangeError.checkValueInInterval(label, 0, 9999);
    RangeError.checkValueInInterval(barcode, 0, 99);
    RangeError.checkValueInInterval(days, 0, 9999);
    if (name.trim().isEmpty || _cp1251(name).length > 40) {
      throw const FormatException('Назва має містити 1–40 символів');
    }
  }
  List<int> encode() {
    final body = <int>[];
    void field(int code, String type, List<int> data) {
      body.addAll(
        'F=${_hex(code, 2)}.$type,${_hex(data.length, 2)}:'.codeUnits,
      );
      body.addAll(data);
    }

    void numField(int code, int value, [int size = 4]) {
      field(
        code,
        size == 2 ? 'W' : 'L',
        List.generate(size, (i) => (value >> (8 * i)) & 255),
      );
    }

    numField(1, department, 2);
    numField(2, number);
    field(4, 'M', [1]);
    field(10, 'S', _cp1251(name));
    numField(6, price);
    if (itemCode > 0) numField(11, itemCode);
    if (label > 0) numField(80, label, 2);
    if (barcode > 0) numField(85, barcode, 2);
    if (days > 0) numField(16, days);
    return [
      ...'W02A${_hex(number, 6)},${_hex(department, 2)}L${_hex(body.length, 4)}:'
          .codeUnits,
      ...body,
      _xor(body),
    ];
  }
}
