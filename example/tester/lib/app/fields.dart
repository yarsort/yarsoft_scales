part of '../main.dart';

enum _Field {
  com('COM1', ''),
  baud('9600', ''),
  host('', ''),
  port('20304', ''),
  address('1', ''),
  decimals('3', ''),
  unitPrice('0.00', ''),
  department('1', 'Відділ'),
  number('1', 'PLU'),
  name('', 'Назва'),
  price('', 'Ціна, грн'),
  itemCode('', 'Код товару'),
  label('1', 'ID етикетки'),
  barcode('1', 'ID штрихкоду'),
  days('', 'Днів');

  const _Field(this.initial, this.caption);
  final String initial, caption;
  // Keep the order compatible with previously saved settings and tabular imports.
  static const connection = [com, baud, host, port, address, decimals];
  static const product = [
    department,
    number,
    name,
    price,
    itemCode,
    label,
    barcode,
    days,
  ];
}
