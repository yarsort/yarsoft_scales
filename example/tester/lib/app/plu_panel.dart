part of '../main.dart';

extension _PluPanel on _StationState {
  Widget catalog() =>
      group('Товари PLU · ${items.length}', Icons.sell_outlined, [
        const Text(
          'Експериментальний обмін. Спершу перевірте один тестовий PLU. Запис може замінити існуючий товар.',
          style: TextStyle(color: Color(0xffa15908)),
        ),
        const SizedBox(height: 16),
        wrap([
          for (final field in _Field.product)
            input(
              field,
              field.caption,
              width: field == _Field.name ? 215 : 118,
              locked: busy,
            ),
        ]),
        const SizedBox(height: 14),
        wrap([
          action(
            'Додати',
            Icons.add,
            busy
                ? null
                : () => run(
                    () async =>
                        add([product(_Field.product.map(txt).toList())]),
                  ),
          ),
          action(
            'Вставити з Excel',
            Icons.paste,
            busy
                ? null
                : () => run(() async {
                    final data =
                        (await Clipboard.getData('text/plain'))?.text ?? '';
                    final batch = const LineSplitter()
                        .convert(data)
                        .where((s) => s.trim().isNotEmpty)
                        .map(
                          (s) => product(
                            s.split('\t').map((v) => v.trim()).toList(),
                          ),
                        )
                        .toList();
                    if (batch.isEmpty) {
                      throw const FormatException('Буфер порожній');
                    }
                    add(batch);
                  }),
          ),
          action(
            'Прочитати PLU',
            Icons.download_outlined,
            online && !busy
                ? () => run(() async {
                    final bytes = await device!.readPlu(
                      integer(_Field.department),
                      integer(_Field.number),
                    );
                    message = 'Отримано PLU · ${bytes.length} байт у журналі';
                  })
                : null,
          ),
        ]),
        const SizedBox(height: 10),
        const Text(
          'Excel без заголовків, у порядку полів. Перші чотири колонки обов’язкові.',
          style: TextStyle(color: muted),
        ),
        if (items.isNotEmpty) ...[
          SizedBox(
            height: 150,
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final x = items[i];
                return Row(
                  children: [
                    Expanded(
                      child: Text('${x.department} / ${x.number}    ${x.name}'),
                    ),
                    Text('${(x.price / 100).toStringAsFixed(2)} грн'),
                    IconButton(
                      onPressed: busy
                          ? null
                          : () => refresh(() {
                              items.removeAt(i);
                              confirm = false;
                            }),
                      icon: const Icon(Icons.close, size: 16),
                    ),
                  ],
                );
              },
            ),
          ),
          wrap([
            action(
              confirm ? 'Підтвердити запис ${items.length}' : 'Передати у ваги',
              Icons.upload,
              online && !busy
                  ? () => confirm ? run(upload) : refresh(() => confirm = true)
                  : null,
              primary: true,
            ),
            if (confirm)
              action(
                'Скасувати',
                Icons.close,
                () => refresh(() => confirm = false),
              ),
          ]),
        ],
      ]);
}
