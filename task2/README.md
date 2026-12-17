# Нотатки у файлі

Flutter-застосунок для створення, редагування, пошуку та видалення нотаток із локальним збереженням у форматі JSON.

## Архітектура

- `lib/models/note.dart` - модель `Note` із `toJson()`, строгою валідацією у `Note.fromJson()`, `copyWith()`, `==` та `hashCode`.
- `lib/repositories/notes_file_store.dart` - кросплатформний інтерфейс сховища з умовним імпортом:
  - `notes_file_store_io.dart` - збереження у реальний файл `notes.json` в каталозі документів застосунку. Підтримує ін'єкцію `directoryProvider` для тестів із тимчасовими каталогами.
  - `notes_file_store_web.dart` - сумісна реалізація для Web через `shared_preferences`.
- `lib/repositories/notes_repository.dart` - репозиторій `NotesRepository` з методами `load()`, `save(Note)`, `delete(String id)`, `resetCorruptedStorage()` і `corruptStorageForDemo()`, а також винятком `NotesStorageException`.
- `lib/theme/editorial_theme.dart` - візуальна тема.
- `lib/screens/notes_screen.dart` та `lib/widgets/note_editor_dialog.dart` - адаптивний інтерфейс зі списком/сіткою нотаток, пошуком, діалогом редагування, підтвердженням видалення та відновленням пошкодженого JSON.

## Обробка граничних випадків

- **Відсутній файл `notes.json`** - `load()` повертає порожній список `[]` без помилок.
- **Порожній файл або лише пробіли** - `load()` коректно повертає `[]`.
- **Пошкоджений JSON** - `load()` кидає `NotesStorageException` зі зрозумілим українським повідомленням, а інтерфейс показує картку помилки з кнопками **Повторити** та **Очистити пошкоджений файл**.
- **Жива демонстрація** - у меню AppBar доступний пункт **Тест пошкодженого JSON**, який записує некоректний JSON і одразу демонструє захищену обробку помилки.

## Запуск і тестування

```bash
flutter pub get
dart analyze
flutter test
flutter run -d chrome
```