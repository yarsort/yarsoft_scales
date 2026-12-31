# YarSoft Scales

[English](README.md) · [Українська](README.uk.md) · [YarSoft](https://yarsoft.com.ua/) · [Історія змін](CHANGELOG.md) · [MIT](LICENSE)

Зчитуйте вагу через COM-порт або TCP у Windows. Отримуйте потік вимірювань, передавайте ціну за кілограм у підтримуваних режимах та обмінюйтеся картками товарів PLU з CAS CL5000 через експериментальний клієнт.

## Встановлення

Windows · Dart `>=3.13.5 <4.0.0` · Flutter за бажанням

```sh
dart pub add yarsoft_scales
```

Для Flutter-проєктів виконайте `flutter pub add yarsoft_scales`. Сама бібліотека працює без Flutter.

## Протоколи та драйвери

Виберіть профіль за режимом прошивки. Для послідовного зв’язку бібліотека використовує Win32 FFI. За потреби встановіть драйвер USB-адаптера й перевірте, чи Windows призначила COM-порт. Відкриття порту не підтверджує сумісність протоколу.

| Обладнання | `Profile` | Операції | Передача ціни |
|---|---|---|---|
| Промприлад ВТА-60 / ВН 0, 1 | `vta`, `stream` | Опитування або потік, тара, обнулення | Ні |
| ВТА-60 П-7 режим 2 | `vta2` | Вага, ціна, сума, тара · 8E1 | Так |
| ВН 5, 6 | `vn5`, `vn6` | Ціна в запиті ваги · 4800 8E1 | Так |
| ВН 7, 8 / ВТА-60 6-АС-С / Дніпровес ВТД РС | `vn7`, `vn8`, `ac0`, `ac1`, `vtdRs` | Окрема команда ціни · 4800 8E1 | Так |
| CAS Dialog 06 / ECR 12 | `casDialog` | Вага, підтвердження, статус · 9600 7O1 | Так |
| CAS AD, сумісні AP/ER, ВН 2 | `cas`, `vn2` | DC1 вага, за підтримки DC2 ціна й сума | Ні |
| ВН 3, 4 | `vn3`, `vn4` | Приймання кадрів CAS або ASCII | Ні |
| Техноваги TWP-25 | `twp` | Нетто, брутто, тара. Стабільність невідома | Ні |
| CAS CL5000 | `cl` | Експериментальний обмін каталогом через TCP | Лише в PLU |

## Зчитування стабільної ваги

Укажіть порт, швидкість і адресу ваг. Для TCP використовуйте `Scales.connect(driver, host, port, tcp: true)`. Дочекайтеся завершення кожної операції перед наступною. Після тайм-ауту підключіться повторно.

```dart
import 'package:yarsoft_scales/yarsoft_scales.dart';

Future<void> main() async {
  final driver = ScaleDriver(Profile.vta, address: 1);
  final scales = await Scales.connect(driver, 'COM3', 9600);
  try {
    final reading = await scales.read();
    if (reading.stable != true || reading.kg <= 0) {
      throw StateError('Positive stable weight required');
    }
    print(reading.kg);
  } finally {
    scales.close();
  }
}
```

Для безперервного зважування використовуйте `scales.watch()`. Приклад відхиляє покази з невідомою стабільністю, зокрема TWP-25. Перед роботою перевірте покази контрольним вантажем.

## Передача ціни за кілограм

Функція змінює активну ціну. Для 12,34 грн/кг передайте `1234`. Перед прийняттям ваги перевірте ціну у відповіді.

```dart
import 'package:yarsoft_scales/yarsoft_scales.dart';

Future<Reading> weighAtPrice(Scales scales, int minor) async {
  final profile = scales.driver.profile;
  if (!profile.supportsPrice) throw UnsupportedError(profile.name);
  RangeError.checkValueInInterval(minor, 0, profile.maxPriceMinor);
  final reading = await scales.readWithPrice(minor);
  if (reading.price != minor || reading.stable != true || reading.kg <= 0) {
    throw StateError('Check price and weight');
  }
  return reading;
}
```

## CAS CL5000

Спочатку створіть резервну копію каталогу. Тестер приймає рядки без заголовків із табуляцією між полями. Вкажіть відділ, PLU, назву й ціну, потім за потреби код товару, ID етикетки, ID формату штрихкоду та строк придатності в днях. Використовуйте наявні шаблони й назву до 40 байтів у Windows-1251.

`readPlu` повертає необроблені поля. `writePlu` очікує підтвердження від ваг. Після переривання перевірте останню позицію перед повтором. Надрукуйте пробну етикетку на вагах. Віддалений друк, редагування макетів і видалення PLU не підтримуються.

[Приклад](example/yarsoft_scales_example.dart) · [Протоколи](doc/protocols.md) · [Інтеграція](doc/integration.md) · [Клієнт CL5000](lib/src/protocols/cas/cl5000.dart)

Для перевірки кадрів без обладнання виконайте `dart tool/check_protocols.dart`. Повний набір тестів також потребує локального TCP-з’єднання.

## Тестування та підтримка

[GitHub](https://github.com/yarsort/yarsoft_scales) · [Issues](https://github.com/yarsort/yarsoft_scales/issues) · [Тестер для Windows](https://github.com/yarsort/yarsoft_scales/tree/master/example/tester)

Поки репозиторій приватний, ці посилання потребують доступу. Тестер на Flutter не входить до пакета pub.dev. Встановіть Flutter для Windows і виконайте команди з кореня репозиторію.

```sh
dart analyze lib
dart test
cd example/tester
flutter pub get
flutter run -d windows
```

Автоматичні тести імітують обладнання. Перед запуском перевірте роботу на потрібній моделі та версії прошивки. У повідомленні про помилку вкажіть версію пакета, протокол і тип підключення. Вилучіть конфіденційні дані з журналів.

## Ліцензія

[MIT](LICENSE) © 2026 YarSoft. Драйвери та SDK постачальників розповсюджуються окремо на їхніх умовах.
