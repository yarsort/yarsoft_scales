part of '../main.dart';

extension _Weighing on _StationState {
  Future<void> measure([Measure m = Measure.net]) async {
    final r = await device!.read(m);
    if (!active) return;
    refresh(() {
      caption = ['Маса', 'Брутто', 'Маса тари', 'Маса та вартість'][m.index];
      weight = r;
      message = r.stable == null
          ? 'Протокол не передає стан стабільності'
          : r.stable!
          ? 'Маса стабільна'
          : 'Зачекайте стабілізації';
      if (r.tare) message += ' · Тара';
      if (r.zero) message += ' · Нуль';
      if (r.price != null) {
        message += ' · Ціна ${r.price} · Сума ${r.total} (молодші одиниці)';
      }
    });
  }

  Future<void> monitor() async {
    auto = true;
    while (active && auto) {
      await measure();
      if (!p.passive) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
    }
  }

  Future<void> command(Future<void> Function() send) async {
    weight = null;
    await send();
    message = 'Команду передано. Перевірте покази на вагах';
  }
}
