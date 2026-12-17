import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task3_users_offline/repositories/users_repository.dart';
import 'package:task3_users_offline/screens/users_screen.dart';
import 'package:task3_users_offline/theme/app_theme.dart';

const String _widgetSampleJson = '''
[
  {
    "id": 1,
    "name": "Leanne Graham",
    "username": "Bret",
    "email": "Sincere@april.biz",
    "address": {
      "street": "Kulas Light",
      "suite": "Apt. 556",
      "city": "Gwenborough",
      "zipcode": "92998-3874",
      "geo": {
        "lat": "-37.3159",
        "lng": "81.1496"
      }
    },
    "phone": "1-770-736-8031 x56442",
    "website": "hildegard.org",
    "company": {
      "name": "Romaguera-Crona",
      "catchPhrase": "Multi-layered client-server neural-net"
    }
  }
]
''';

Widget _buildTestApp(UsersRepository repository) {
  return MaterialApp(
    theme: AppTheme.darkTheme,
    home: UsersScreen(repository: repository),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders Loading state while request is in progress',
      (tester) async {
    final completer = Completer<http.Response>();
    final client = MockClient((request) => completer.future);
    final prefs = await SharedPreferences.getInstance();
    final repository = UsersRepository(client: client, preferences: prefs);

    await tester.pumpWidget(_buildTestApp(repository));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Завантаження користувачів...'), findsOneWidget);

    completer.complete(
      http.Response(
        _widgetSampleJson,
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('renders Error state with retry button and reloads on tap',
      (tester) async {
    var attempts = 0;
    final client = MockClient((request) async {
      attempts++;
      if (attempts == 1) {
        return http.Response('Server Error', 500);
      }
      return http.Response(
        _widgetSampleJson,
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final prefs = await SharedPreferences.getInstance();
    final repository = UsersRepository(client: client, preferences: prefs);

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Не вдалося завантажити дані'), findsOneWidget);
    expect(find.textContaining('500'), findsOneWidget);
    expect(find.text('Повторити'), findsOneWidget);

    await tester.tap(find.text('Повторити'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('renders Empty list state when server returns empty array',
      (tester) async {
    final client = MockClient((request) async {
      return http.Response(
        '[]',
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final prefs = await SharedPreferences.getInstance();
    final repository = UsersRepository(client: client, preferences: prefs);

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Список користувачів порожній'), findsOneWidget);
    expect(find.text('Оновити'), findsOneWidget);
  });

  testWidgets('renders Data state with nested Address and opens details sheet',
      (tester) async {
    final client = MockClient((request) async {
      return http.Response(
        _widgetSampleJson,
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final prefs = await SharedPreferences.getInstance();
    final repository = UsersRepository(client: client, preferences: prefs);

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('@Bret'), findsOneWidget);
    expect(find.text('Sincere@april.biz'), findsOneWidget);
    expect(find.text('Romaguera-Crona'), findsOneWidget);
    expect(
      find.text('Gwenborough, Kulas Light, Apt. 556, 92998-3874'),
      findsOneWidget,
    );

    await tester.tap(find.text('Leanne Graham'));
    await tester.pumpAndSettle();

    expect(find.text('Контактна інформація'), findsOneWidget);
    expect(find.text('hildegard.org'), findsOneWidget);
    expect(find.text('-37.3159, 81.1496'), findsOneWidget);
  });

  testWidgets('shows offline cache banner when network fails with cached data',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      UsersRepository.cacheDataKey: _widgetSampleJson,
      UsersRepository.cacheTimestampKey: DateTime(2026, 6, 15, 11, 45).toIso8601String(),
    });
    final prefs = await SharedPreferences.getInstance();
    final client = MockClient((request) async {
      throw http.ClientException('No internet');
    });
    final repository = UsersRepository(client: client, preferences: prefs);

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Офлайн-режим: показано кешовані дані від'),
      findsOneWidget,
    );
    expect(find.text('Leanne Graham'), findsOneWidget);
  });
}
