import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:task2_file_notes/models/note.dart';
import 'package:task2_file_notes/repositories/notes_file_store_io.dart';
import 'package:task2_file_notes/repositories/notes_repository.dart';

void main() {
  group('Note model', () {
    test('serializes to JSON and deserializes back cleanly', () {
      final Note original = Note(
        id: 'note-1',
        title: 'Плани на модульний контроль',
        body: 'Реалізувати збереження у файл JSON та написати тести.',
        updatedAt: DateTime.utc(2026, 5, 14, 10, 30, 45),
      );

      final Map<String, dynamic> json = original.toJson();
      final Note restored = Note.fromJson(json);

      expect(restored, equals(original));
      expect(restored.hashCode, equals(original.hashCode));
      expect(json['updatedAt'], equals('2026-05-14T10:30:45.000Z'));
    });

    test('throws FormatException when required fields are missing or invalid', () {
      expect(
        () => Note.fromJson(<String, dynamic>{
          'title': 'Без id',
          'body': 'Текст',
          'updatedAt': '2026-05-14T10:30:45.000Z',
        }),
        throwsFormatException,
      );

      expect(
        () => Note.fromJson(<String, dynamic>{
          'id': 'note-2',
          'title': 123,
          'body': 'Текст',
          'updatedAt': '2026-05-14T10:30:45.000Z',
        }),
        throwsFormatException,
      );

      expect(
        () => Note.fromJson(<String, dynamic>{
          'id': 'note-3',
          'title': 'Некоректна дата',
          'body': 'Текст',
          'updatedAt': 'not-a-valid-date',
        }),
        throwsFormatException,
      );
    });
  });

  group('NotesRepository with real temp directory', () {
    late Directory tempDir;
    late NotesRepository repository;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('task2_file_notes_test_');
      repository = NotesRepository(
        store: IoNotesFileStore(directoryProvider: () async => tempDir),
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    File notesFile() {
      return File('${tempDir.path}${Platform.pathSeparator}notes.json');
    }

    test('load returns empty list when notes.json does not exist', () async {
      final List<Note> notes = await repository.load();
      expect(notes, isEmpty);
    });

    test('load returns empty list when notes.json is empty or whitespace', () async {
      await notesFile().writeAsString('   \n\t  ');
      final List<Note> notes = await repository.load();
      expect(notes, isEmpty);
    });

    test('save creates a new note and persists it to notes.json', () async {
      final Note note = Note(
        id: 'n1',
        title: 'Перша нотатка',
        body: 'Збережено у тимчасовому каталозі.',
        updatedAt: DateTime.utc(2026, 5, 14, 9, 0),
      );

      await repository.save(note);

      expect(await notesFile().exists(), isTrue);
      final List<Note> loaded = await repository.load();
      expect(loaded, hasLength(1));
      expect(loaded.first, equals(note));
    });

    test('save updates an existing note in-place without duplicating', () async {
      final Note older = Note(
        id: 'n1',
        title: 'Початковий заголовок',
        body: 'Початковий текст',
        updatedAt: DateTime.utc(2026, 5, 14, 9, 0),
      );
      final Note another = Note(
        id: 'n2',
        title: 'Друга нотатка',
        body: 'Текст другої нотатки',
        updatedAt: DateTime.utc(2026, 5, 14, 10, 0),
      );

      await repository.save(older);
      await repository.save(another);

      final Note updated = older.copyWith(
        title: 'Оновлений заголовок',
        body: 'Оновлений текст',
        updatedAt: DateTime.utc(2026, 5, 14, 12, 0),
      );
      await repository.save(updated);

      final List<Note> loaded = await repository.load();
      expect(loaded, hasLength(2));
      expect(loaded.first.id, equals('n1'));
      expect(loaded.first.title, equals('Оновлений заголовок'));
      expect(loaded.first.body, equals('Оновлений текст'));
      expect(loaded.last.id, equals('n2'));
    });

    test('delete removes matching note and persists updated JSON', () async {
      final Note first = Note(
        id: 'n1',
        title: 'Нотатка 1',
        body: 'Текст 1',
        updatedAt: DateTime.utc(2026, 5, 14, 9, 0),
      );
      final Note second = Note(
        id: 'n2',
        title: 'Нотатка 2',
        body: 'Текст 2',
        updatedAt: DateTime.utc(2026, 5, 14, 10, 0),
      );

      await repository.save(first);
      await repository.save(second);
      await repository.delete('n1');

      final List<Note> loaded = await repository.load();
      expect(loaded, hasLength(1));
      expect(loaded.single.id, equals('n2'));
    });

    test('load throws NotesStorageException on broken JSON syntax', () async {
      await notesFile().writeAsString('[{"id": "broken", "title": ');

      expect(
        () => repository.load(),
        throwsA(
          isA<NotesStorageException>().having(
            (NotesStorageException e) => e.message,
            'message',
            contains('пошкоджено'),
          ),
        ),
      );
    });

    test('load throws NotesStorageException when root JSON is not a list', () async {
      await notesFile().writeAsString('{"id": "n1", "title": "Not a list"}');

      expect(
        () => repository.load(),
        throwsA(
          isA<NotesStorageException>().having(
            (NotesStorageException e) => e.message,
            'message',
            contains('списком'),
          ),
        ),
      );
    });

    test('resetCorruptedStorage recovers corrupted file to empty list', () async {
      await repository.corruptStorageForDemo();
      await expectLater(
        repository.load(),
        throwsA(isA<NotesStorageException>()),
      );

      await repository.resetCorruptedStorage();
      final List<Note> loaded = await repository.load();
      expect(loaded, isEmpty);
    });
  });
}
