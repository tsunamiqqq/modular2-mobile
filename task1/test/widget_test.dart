import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task1_search_history/main.dart';
import 'package:task1_search_history/services/search_history_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('adds queries, raises tapped item to top, removes and clears', (
    WidgetTester tester,
  ) async {
    final service = await SearchHistoryService.create();

    await tester.pumpWidget(SearchHistoryApp(historyService: service));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty_history_state')), findsOneWidget);
    expect(find.text('0 / 10'), findsOneWidget);

    await tester.tap(find.byKey(const Key('search_submit_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('empty_query_feedback')), findsOneWidget);
    expect(find.text('0 / 10'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search_input_field')), 'Flutter');
    await tester.tap(find.byKey(const Key('search_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.byKey(const Key('history_tile_0')), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search_input_field')), 'Dart');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('2 / 10'), findsOneWidget);
    expect(await service.getAll(), equals(<String>['Dart', 'Flutter']));

    await tester.ensureVisible(find.byKey(const Key('history_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_tile_1')));
    await tester.pumpAndSettle();

    expect(await service.getAll(), equals(<String>['Flutter', 'Dart']));

    await tester.ensureVisible(find.byKey(const Key('delete_history_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete_history_1')));
    await tester.pumpAndSettle();

    expect(find.text('1 / 10'), findsOneWidget);
    expect(await service.getAll(), equals(<String>['Flutter']));

    await tester.ensureVisible(find.byKey(const Key('clear_all_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('clear_all_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('confirm_clear_all_button')));
    await tester.pumpAndSettle();

    expect(find.text('0 / 10'), findsOneWidget);
    expect(find.byKey(const Key('empty_history_state')), findsOneWidget);
    expect(await service.getAll(), isEmpty);
  });
}
