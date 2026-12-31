part of '../main.dart';

extension _WeightPanel on _StationState {
  Widget panel() {
    final ready = online && !busy;
    final r = weight;
    return group(caption, Icons.scale_outlined, [
      Center(
        child: Text(
          r == null
              ? '··· кг'
              : '${r.kg.toStringAsFixed(3).replaceAll('.', ',')} кг',
          style: TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.w600,
            color: r == null
                ? muted
                : r.stable == true
                ? green
                : ink,
          ),
        ),
      ),
      const SizedBox(height: 20),
      wrap([
        action(
          'Зчитати вагу',
          Icons.scale,
          ready ? () => run(measure) : null,
          primary: true,
        ),
        action(
          auto ? 'Зупинити' : 'Безперервно',
          auto ? Icons.stop : Icons.repeat,
          auto
              ? () => refresh(() => auto = false)
              : ready
              ? () => run(monitor)
              : null,
        ),
        if (p.keys || p.binaryPrice)
          action(
            'Тарувати',
            Icons.inventory_2_outlined,
            ready ? () => run(() => command(device!.tare)) : null,
          ),
        if (p.keys)
          action(
            'Обнулити',
            Icons.exposure_zero,
            ready ? () => run(() => command(device!.zero)) : null,
          ),
        if (p == Profile.cas || p == Profile.vn2)
          action(
            'Маса й ціна · DC2',
            Icons.sell_outlined,
            ready ? () => run(() => measure(Measure.priced)) : null,
          ),
        if (p == Profile.twp)
          for (final m in [Measure.gross, Measure.tare])
            action(
              m == Measure.gross ? 'Брутто' : 'Маса тари',
              Icons.scale,
              ready ? () => run(() => measure(m)) : null,
            ),
        if (p.supportsPrice) ...[
          input(_Field.unitPrice, 'Ціна, грн', width: 110),
          action(
            'Передати ціну',
            Icons.sell_outlined,
            ready
                ? () => run(() async {
                    weight = null;
                    final price = money(txt(_Field.unitPrice));
                    if (p.priceInRequest) {
                      final r = await device!.readWithPrice(price);
                      if (r.price != price) {
                        throw const FormatException('Ціна не збігається');
                      }
                      weight = r;
                      caption = 'Маса';
                      message = 'Ціну підтверджено';
                    } else {
                      await command(() => device!.setPrice(price));
                    }
                  })
                : null,
          ),
        ],
      ]),
    ]);
  }
}
