# YarSoft Scales Tester

Окремий застосунок Flutter для Windows. Відкрийте каталог example/tester як проєкт в Android Studio. Залежність на локальну бібліотеку задано через відносний шлях ../.. . Тестер не входить до архіву бібліотеки для pub.dev.

```powershell
flutter pub get
flutter run -d windows
```

Виберіть [профіль ваг](../../doc/protocols.md), підключіться до порту та звірте покази з дисплеєм. Перед записом товарів перевірте тестовий PLU. Закрийте порт перед запуском іншої касової програми.

## Робоче вікно

[Station](lib/app/station.dart) зберігає стан, журнал і параметри сеансу. [Поля](lib/app/fields.dart) визначають порядок налаштувань та імпорту. Налаштування записуються в каталог YarSoft/Scales локального профілю Windows. Черга PLU зберігається лише в пам’яті.

| Частина | Вигляд | Дії |
|---|---|---|
| Канал | [Панель](lib/app/connection_panel.dart) | [З’єднання](lib/app/connection.dart) |
| Покази | [Панель](lib/app/weight_panel.dart) | [Зважування](lib/app/weighing.dart) |
| PLU | [Таблиця](lib/app/plu_panel.dart) | [Перевірка й передача](lib/app/catalog.dart) |



