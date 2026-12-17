import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task2_file_notes/main.dart';
import 'package:task2_file_notes/repositories/notes_file_store.dart';
import 'package:task2_file_notes/repositories/notes_repository.dart';

class _InMemoryNotesFileStore implements NotesFileStore {
  _InMemoryNotesFileStore({this.content});

  String? content;

  @override
  Future<String?> readContent() async => content;

  @override
  Future<void> writeContent(String nextContent) async {
    content = nextContent;
  }

  @override
  Future<void> deleteFile() async {
    content = null;
  }

  @override
  Future<String> describeLocation() async => 'memory/notes.json';
}

void main() {
  testWidgets('creates, edits, and deletes a note through the UI', (
    WidgetTester tester,
  ) async {
    final _InMemoryNotesFileStore store = _InMemoryNotesFileStore();
    final NotesRepository repository = NotesRepository(store: store);

    await tester.pumpWidget(NotesApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('empty_notes_state')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('add_note_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('note_title_field')),
      'Список покупок',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('note_body_field')),
      'Кава, хліб, яблука',
    );
    await tester.tap(find.byKey(const ValueKey<String>('note_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Список покупок'), findsOneWidget);
    expect(find.text('Кава, хліб, яблука'), findsOneWidget);
    expect(find.text('1 нотатка'), findsOneWidget);

    await tester.tap(find.text('Список покупок'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('note_title_field')),
      'Оновлений список покупок',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('note_body_field')),
      'Кава, сир, груші',
    );
    await tester.tap(find.byKey(const ValueKey<String>('note_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Оновлений список покупок'), findsOneWidget);
    expect(find.text('Кава, сир, груші'), findsOneWidget);
    expect(find.text('1 нотатка'), findsOneWidget);

    final Finder deleteIcon = find.byIcon(Icons.delete_outline_rounded);
    expect(deleteIcon, findsOneWidget);
    await tester.tap(deleteIcon);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('confirm_delete_button')));
    await tester.pumpAndSettle();

    expect(find.text('Оновлений список покупок'), findsNothing);
    expect(find.byKey(const ValueKey<String>('empty_notes_state')), findsOneWidget);
  });

  testWidgets('renders graceful error UI on corrupted JSON and recovers cleanly', (
    WidgetTester tester,
  ) async {
    final _InMemoryNotesFileStore store = _InMemoryNotesFileStore(
      content: '{"broken": [1, 2, ',
    );
    final NotesRepository repository = NotesRepository(store: store);

    await tester.pumpWidget(NotesApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('corrupted_error_card')), findsOneWidget);
    expect(find.text('Помилка читання файлу нотаток'), findsOneWidget);
    expect(find.text('Повторити'), findsOneWidget);
    expect(find.text('Очистити пошкоджений файл'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('retry_load_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('corrupted_error_card')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('reset_storage_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('corrupted_error_card')), findsNothing);
    expect(find.byKey(const ValueKey<String>('empty_notes_state')), findsOneWidget);
  });
}
