# Інтеграція YarSoft Scales

[Огляд](../README.md) · [Опис пакетів](protocols.md) · [Приклад](../example/yarsoft_scales_example.dart)

## Підключення

У каталозі застосунку виконайте `dart pub add yarsoft_scales` або `flutter pub add yarsoft_scales`.

Для локальної розробки замість пакета з pub.dev можна використати вихідний код. Для сусідніх каталогів додайте залежність до pubspec.yaml застосунку.

```yaml
dependencies:
  yarsoft_scales:
    path: ../yarsoft_scales
```

Після flutter pub get імпортуйте лише публічну бібліотеку.

```dart
import 'package:yarsoft_scales/yarsoft_scales.dart';

Future<double> weigh(String port, int address) async {
  final scales = await Scales.connect(
    ScaleDriver(Profile.vta, address: address), port, 9600,
  );
  try {
    final reading = await scales.read();
    if (reading.stable != true || reading.kg <= 0) {
      throw StateError('Positive stable weight required');
    }
    return reading.kg;
  } finally {
    scales.close();
  }
}
```

Для мережевого підключення другий аргумент містить хост, третій - номер порту. Наприклад, `Scales.connect(ScaleDriver(Profile.cl), host, 20304, tcp: true)`. Програма не визначає протокол автоматично.

## Як проходить команда

1. [Scales](../lib/src/session.dart) відкриває канал, перевіряє зайнятість і збирає кадри з окремих порцій байтів.
2. [ScaleDriver](../lib/src/driver.dart) вибирає реалізацію за [Profile](../lib/src/models/profile.dart) і перевіряє вид запиту.
3. [Протокол](../lib/src/protocols/protocol.dart) виконує підготовку, визначає початок і довжину кадру та декодує [Reading](../lib/src/models/reading.dart).
4. [COM](../lib/src/transports/com.dart) використовує [Win32 FFI](../lib/src/transports/serial.dart). [TCP](../lib/src/transports/tcp.dart) працює через Socket. Для тестів передайте власний [ScaleLink](../lib/src/transports/link.dart) у конструктор Scales.

## Публічні операції

| Виклик | Результат |
|---|---|
| read() | Одне вимірювання або очікування події |
| read(Measure.priced) | Маса, ціна та сума CAS DC2 |
| read(Measure.gross), read(Measure.tare) | Брутто або маса тари TWP-25 |
| watch() | Потік показів. Стандартна пауза між запитами 300 мс. Пасивні режими чекають даних |
| tare(), zero() | Передача команди без підтвердження зміни показів |
| setPrice(1234) | Передача ціни 12,34 грн. У режимах ВН 5/6 споживає відповідь з масою |
| readWithPrice(1234) | Передача ціни та отримання маси й ціни для звірки. Доступність визначає profile.supportsPrice |
| readPlu(1, 16) | Байти полів товару №16 у відділі 1 |
| writePlu(Plu(16, 'Яблука', 3250)) | Запис вагового товару за 32,50 грн у відділ 1 |
| close() | Закриття сесії. Активна операція завершується перед звільненням каналу |

Не виконуйте дві команди одночасно. Зупиніть читання потоку перед іншою дією. Значення stable може бути true, false або null. Останнє означає, що даних про стабільність немає. Прапорці zero і tare відображають лише ознаки, доступні у вибраному протоколі.

## Діагностика

| Симптом | Що перевірити |
|---|---|
| StateError | Канал закритий або попередній запит ще виконується |
| UnsupportedError | Команда відсутня в поточному профілі. Канал залишається відкритим |
| TimeoutException | За стандартні 3 секунди не надійшла відповідь. Перевірте адресу, режим передачі, швидкість та парність |
| FormatException | Зіставте журнал RX з описом кадру, перевірте контрольну суму, одиниці та перевантаження |
| OSError або SocketException | Перевірте зайнятість порту, драйвер адаптера чи мережеву адресу |

Після помилки обміну відкрийте нову сесію. Параметр log приймає функцію для журналу TX/RX. У запис потрапляють перші 256 байтів порції. Не повторюйте запис PLU без перевірки останнього товару.

## Додавання протоколу

Створіть реалізацію _Protocol у каталозі виробника. Додайте part у [бібліотеку](../lib/yarsoft_scales.dart), профіль та вибір у ScaleDriver. Опишіть підтримувані команди й доступність кнопок. Для нового формату додайте тести валідного, розірваного й пошкодженого кадру через [імітацію каналу](../test/support/fake_link.dart) та підключіть їх до [автономного запуску](../tool/check_protocols.dart).

