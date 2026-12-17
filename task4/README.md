# Завдання 4 - Автоматизовані тести

Самостійний Flutter-проєкт для **Завдання 4** Модульної контрольної роботи 2. Містить повний набір автоматичних тестів і тривкладковий інтерактивний інтерфейс для наочної демонстрації під час захисту.

## Структура проєкту

- `lib/models/cart.dart` - клас `Cart` з перевіркою `qty <= 0`.
- `lib/services/search_history_service.dart` - сервіс історії пошуку на базі `SharedPreferences`.
- `lib/screens/search_history_screen.dart` - екран історії пошуку із Завдання 1.
- `lib/models/user.dart` - моделі `User` та вкладена `Address`.
- `lib/repositories/users_repository.dart` - `UsersRepository` з інєкцією `http.Client`, таймаутом 5 с, перевіркою HTTP-статусу та парсингом `https://jsonplaceholder.typicode.com/users`.
- `lib/theme/studio_theme.dart` - тема оформлення Terracotta Sunset & Espresso Studio.
- `lib/main.dart` - інтерактивний застосунок із 3 вкладками:
  1. **Кошик** - додавання/видалення товарів у `Cart` та кнопки перевірки винятків `qty = 0` / `qty = -3`.
  2. **Пошук** - живий екран `SearchHistoryScreen`.
  3. **API і Тести** - запуск реального запиту `UsersRepository`, симуляція `MockClient` і чек-лист усіх тестів.

## Автоматичні тести

### 1. Unit-тести для `Cart` - `test/cart_test.dart`
1. Початковий кошик має `count == 0` і порожній список позицій.
2. `add(id)` за замовчуванням додає `qty = 1` та збільшує `count`.
3. `add(id, qty)` накопичує кількість для одного `id` та підсумовує кілька різних товарів.
4. `remove(id)` видаляє товар, оновлює `count` і безпечно ігнорує неіснуючий `id`.
5. `add(id, 0)` кидає `ArgumentError`.
6. `add(id, -3)` кидає `ArgumentError` без зміни стану кошика.

### 2. Widget-тести для Завдання 1 - `test/search_history_widget_test.dart`
1. Введення пошукового запиту та натискання кнопки пошуку додає запит до списку історії.
2. Порожній або пробільний запит ігнорується.
3. Повторне введення запиту переміщує його на початок списку без дублювання.
4. Видалення елемента прибирає його зі списку історії.

### 3. Тести репозиторію з `MockClient` - `test/users_repository_test.dart`
1. `MockClient` повертає HTTP `200` із JSON-масивом користувачів - перевіряється коректність парсингу `List<User>` та `Address`.
2. `MockClient` повертає HTTP `500` - перевіряється викидання `UsersHttpException` зі `statusCode == 500`.
3. `MockClient` повертає HTTP `404` - перевіряється викидання `UsersHttpException` зі `statusCode == 404`.

## Команди запуску та перевірки

```powershell
cd C:\Users\USER\Desktop\study\modular\task4
flutter pub get
dart analyze
flutter test
flutter run
```