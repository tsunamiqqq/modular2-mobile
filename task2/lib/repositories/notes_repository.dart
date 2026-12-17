import 'dart:convert';

import '../models/note.dart';
import 'notes_file_store.dart';

class NotesStorageException implements Exception {
  const NotesStorageException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class NotesRepository {
  NotesRepository({NotesFileStore? store, String fileName = 'notes.json'})
    : _store = store ?? createPlatformNotesFileStore(fileName: fileName);

  final NotesFileStore _store;

  static const JsonEncoder _jsonEncoder = JsonEncoder.withIndent('  ');

  Future<List<Note>> load() async {
    final String? rawContent;
    try {
      rawContent = await _store.readContent();
    } catch (error) {
      throw NotesStorageException(
        'Не вдалося прочитати файл нотаток. Перевірте доступ до сховища та повторіть спробу.',
        cause: error,
      );
    }

    if (rawContent == null || rawContent.trim().isEmpty) {
      return <Note>[];
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawContent);
    } on FormatException catch (error) {
      throw NotesStorageException(
        'Файл нотаток пошкоджено: некоректний синтаксис JSON. Повторіть читання або очистіть пошкоджений файл.',
        cause: error,
      );
    }

    if (decoded is! List<dynamic>) {
      throw const NotesStorageException(
        'Файл нотаток пошкоджено: коренева структура JSON має бути списком нотаток.',
      );
    }

    final List<Note> notes = <Note>[];
    for (int index = 0; index < decoded.length; index++) {
      final Object? entry = decoded[index];
      if (entry is! Map<dynamic, dynamic>) {
        throw NotesStorageException(
          'Файл нотаток пошкоджено: запис #${index + 1} має некоректну структуру.',
        );
      }

      final Map<String, dynamic> typedMap = <String, dynamic>{};
      for (final MapEntry<dynamic, dynamic> pair in entry.entries) {
        if (pair.key is! String) {
          throw NotesStorageException(
            'Файл нотаток пошкоджено: запис #${index + 1} містить некоректний ключ.',
          );
        }
        typedMap[pair.key as String] = pair.value;
      }

      try {
        notes.add(Note.fromJson(typedMap));
      } on FormatException catch (error) {
        throw NotesStorageException(
          'Файл нотаток пошкоджено: запис #${index + 1} містить некоректні дані (${error.message})',
          cause: error,
        );
      }
    }

    notes.sort((Note a, Note b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  Future<void> save(Note note) async {
    final List<Note> notes = await load();
    final int existingIndex = notes.indexWhere(
      (Note item) => item.id == note.id,
    );

    if (existingIndex >= 0) {
      notes[existingIndex] = note;
    } else {
      notes.add(note);
    }

    notes.sort((Note a, Note b) => b.updatedAt.compareTo(a.updatedAt));
    await _writeAll(notes);
  }

  Future<void> delete(String id) async {
    final List<Note> notes = await load();
    notes.removeWhere((Note item) => item.id == id);
    notes.sort((Note a, Note b) => b.updatedAt.compareTo(a.updatedAt));
    await _writeAll(notes);
  }

  Future<void> resetCorruptedStorage() async {
    try {
      await _store.writeContent('[]');
    } catch (error) {
      throw NotesStorageException(
        'Не вдалося очистити пошкоджений файл нотаток.',
        cause: error,
      );
    }
  }

  Future<void> corruptStorageForDemo() async {
    const String brokenJson =
        '[{"id": "corrupted-demo", "title": "Пошкоджений файл", "updatedAt": ';
    try {
      await _store.writeContent(brokenJson);
    } catch (error) {
      throw NotesStorageException(
        'Не вдалося записати тестові пошкоджені дані у файл.',
        cause: error,
      );
    }
  }

  Future<String> describeStorageLocation() {
    return _store.describeLocation();
  }

  Future<void> _writeAll(List<Note> notes) async {
    final List<Map<String, dynamic>> serialized = notes
        .map((Note note) => note.toJson())
        .toList(growable: false);
    final String formattedJson = _jsonEncoder.convert(serialized);

    try {
      await _store.writeContent(formattedJson);
    } catch (error) {
      throw NotesStorageException(
        'Не вдалося зберегти нотатки у файл.',
        cause: error,
      );
    }
  }
}
