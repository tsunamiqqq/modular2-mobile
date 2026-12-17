import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task1_search_history/services/search_history_service.dart';

void main() {
  group('SearchHistoryService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('adds items with newest query at index 0 and trims whitespace', () async {
      final service = await SearchHistoryService.create();

      await service.add('  Flutter  ');
      await service.add('Dart');
      await service.add('   SharedPreferences   ');

      final history = await service.getAll();
      expect(history, equals(<String>['SharedPreferences', 'Dart', 'Flutter']));
    });

    test('ignores empty and whitespace-only strings', () async {
      final service = await SearchHistoryService.create();

      await service.add('');
      await service.add('     ');
      await service.add('\t\n  ');

      expect(await service.getAll(), isEmpty);
    });

    test('deduplicates existing query and moves it to index 0', () async {
      final service = await SearchHistoryService.create();

      await service.add('Flutter');
      await service.add('Dart');
      await service.add('State Management');
      await service.add('  Flutter  ');

      final history = await service.getAll();
      expect(history, equals(<String>['Flutter', 'State Management', 'Dart']));
      expect(history.length, equals(3));
    });

    test('keeps at most 10 entries and drops oldest items', () async {
      final service = await SearchHistoryService.create();

      for (var i = 1; i <= 13; i++) {
        await service.add('Запит $i');
      }

      final history = await service.getAll();
      expect(history.length, equals(10));
      expect(history.first, equals('Запит 13'));
      expect(history.last, equals('Запит 4'));
      expect(history.contains('Запит 1'), isFalse);
      expect(history.contains('Запит 2'), isFalse);
      expect(history.contains('Запит 3'), isFalse);
    });

    test('removes a specific query and persists the change', () async {
      final service = await SearchHistoryService.create();

      await service.add('Alpha');
      await service.add('Beta');
      await service.add('Gamma');

      await service.remove('Beta');

      expect(await service.getAll(), equals(<String>['Gamma', 'Alpha']));
    });

    test('clears all saved entries and persists empty list', () async {
      final service = await SearchHistoryService.create();

      await service.add('Flutter');
      await service.add('Dart');
      await service.clear();

      expect(await service.getAll(), isEmpty);
    });

    test('persists history across a new SearchHistoryService instance', () async {
      final firstInstance = await SearchHistoryService.create();
      await firstInstance.add('Перший');
      await firstInstance.add('Другий');

      final secondInstance = await SearchHistoryService.create();
      expect(await secondInstance.getAll(), equals(<String>['Другий', 'Перший']));
    });
  });
}
