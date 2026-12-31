part of '../main.dart';

extension _Catalog on _StationState {
  int money(String s) {
    if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(s)) {
      throw const FormatException('Вкажіть ціну до копійок');
    }
    final parts = s.split(RegExp('[.,]'));
    return int.parse(parts.first) * 100 +
        (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  }

  Plu product(List<String> v) {
    if (v.length < 4 || v.length > 8) {
      throw const FormatException('Очікується 4–8 колонок');
    }
    int opt(int i) => i >= v.length || v[i].isEmpty ? 0 : int.parse(v[i]);
    return Plu(
      opt(1),
      v[2],
      money(v[3]),
      department: opt(0),
      itemCode: opt(4),
      label: opt(5),
      barcode: opt(6),
      days: opt(7),
    );
  }

  void add(List<Plu> batch) {
    final keys = items.map((x) => (x.department, x.number)).toSet();
    for (final x in batch) {
      if (!keys.add((x.department, x.number))) {
        throw FormatException(
          'Повтор PLU ${x.number} у відділі ${x.department}',
        );
      }
    }
    items.addAll(batch);
    message = 'Додано товарів: ${batch.length}';
  }

  Future<void> upload() async {
    final count = items.length;
    while (items.isNotEmpty && active) {
      final x = items.first;
      await device!.writePlu(x);
      items.removeAt(0);
      log('Підтверджено PLU ${x.number} · ${count - items.length}/$count');
    }
    message = 'Підтверджено запис товарів: $count';
  }
}
