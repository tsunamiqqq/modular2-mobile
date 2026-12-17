# Завдання 3 - Мережа та офлайн-режим

Flutter-застосунок довідника користувачів із завантаженням даних із REST API (`https://jsonplaceholder.typicode.com/users`), таймаутом 5 секунд, перевіркою HTTP-кодів відповіді та офлайн-кешуванням у `SharedPreferences`.

## Основні можливості

- **Моделі `User`, `Address`, `Geo`**:
  - Повна серіалізація `fromJson` / `toJson`, коректні `==` та `hashCode`.
  - Безпечний парсинг за відсутності або `null` у вкладених полях (`address`, `geo`, `company`).
  - Допоміжні методи `Address.formattedAddress` та `User.initials`.
- **Репозиторій `UsersRepository`**:
  - Ін'єкція `http.Client` та `SharedPreferences` для зручного тестування з `MockClient`.
  - Суворий таймаут запиту **5 секунд**.
  - Сувора перевірка статусу `response.statusCode != 200` з викиданням `UsersApiException`.
  - Локальне кешування останньої успішної відповіді та часу збереження.
  - Автоматичний перехід на кешовані дані при `TimeoutException` або мережевій помилці, або показ помилки, якщо кеш порожній.
- **Екран `UsersScreen`**:
  - Явна обробка всіх 4 станів: **Завантаження**, **Помилка**, **Порожній список**, **Дані**.
  - Банер офлайн-кешу із кнопкою **Оновити**.
  - Pull-to-refresh, перемикач **Онлайн / Офлайн** в `AppBar`, меню демонстрації станів та детальна панель користувача.

## Структура проєкту

- `lib/main.dart` - точка входу застосунку та підключення теми `AppTheme.darkTheme`.
- `lib/theme/app_theme.dart` - темна палітра *Midnight Slate & Electric Mint/Indigo*.
- `lib/models/user.dart` - моделі `User`, `Address`, `Geo`.
- `lib/repositories/users_repository.dart` - HTTP-клієнт, таймаут, перевірка кодів, кеш.
- `lib/screens/users_screen.dart` - головний екран користувачів, картки та bottom sheet.
- `test/users_repository_test.dart` - модульні тести репозиторію та моделей із `MockClient`.
- `test/widget_test.dart` - віджет-тести всіх 4 станів та офлайн-банера.

## Запуск і перевірка

```powershell
flutter pub get
dart analyze
flutter test
flutter run -d chrome
```