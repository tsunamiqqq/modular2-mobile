import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task4_tests_suite/screens/search_history_screen.dart';
import 'package:task4_tests_suite/services/search_history_service.dart';

void main() {
  group('SearchHistoryScreen widget tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('entering a query and submitting displays it in the history list', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SearchHistoryScreen(service: SearchHistoryService()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('search_input_field')),
        'Flutter widgets',
      );
      await tester.tap(find.byKey(const Key('search_submit_button')));
      await tester.pumpAndSettle();

      final listFinder = find.byKey(const Key('search_history_list'));
      expect(listFinder, findsOneWidget);
      expect(
        find.descendant(of: listFinder, matching: find.text('Flutter widgets')),
        findsOneWidget,
      );
    });

    testWidgets('submitting an empty or whitespace query is ignored', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SearchHistoryScreen(service: SearchHistoryService()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('search_input_field')),
        '   ',
      );
      await tester.tap(find.byKey(const Key('search_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('search_history_list')), findsNothing);
      expect(find.text('Історія пошуку порожня'), findsOneWidget);
    });

    testWidgets('submitting a duplicate query moves it to the top without duplicates', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SearchHistoryScreen(service: SearchHistoryService()),
        ),
      );
      await tester.pumpAndSettle();

      final inputFinder = find.byKey(const Key('search_input_field'));
      final submitFinder = find.byKey(const Key('search_submit_button'));

      await tester.enterText(inputFinder, 'Dart');
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      await tester.enterText(inputFinder, 'SharedPreferences');
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      await tester.enterText(inputFinder, 'Dart');
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      final listFinder = find.byKey(const Key('search_history_list'));
      expect(
        find.descendant(of: listFinder, matching: find.text('Dart')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('history_item_0')),
          matching: find.text('Dart'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('history_item_1')),
          matching: find.text('SharedPreferences'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('removing a history item deletes it from the list', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SearchHistoryScreen(service: SearchHistoryService()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('search_input_field')),
        'MockClient',
      );
      await tester.tap(find.byKey(const Key('search_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('MockClient'), findsOneWidget);

      await tester.tap(find.byTooltip('Видалити запит'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('search_history_list')), findsNothing);
      expect(find.text('Історія пошуку порожня'), findsOneWidget);
    });
  });
}
