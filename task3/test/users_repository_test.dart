import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task3_users_offline/models/user.dart';
import 'package:task3_users_offline/repositories/users_repository.dart';

const String _sampleUsersJson = '''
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
  },
  {
    "id": 2,
    "name": "Ervin Howell",
    "username": "Antonette",
    "email": "Shanna@melissa.tv",
    "address": {
      "street": "Victor Plains",
      "suite": "Suite 879",
      "city": "Wisokyburgh",
      "zipcode": "90566-7771"
    },
    "phone": "010-692-6593 x09125",
    "website": "anastasia.net",
    "company": {
      "name": "Deckow-Crist"
    }
  }
]
''';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('User & Address model', () {
    test('safely parses missing or null nested fields without throwing', () {
      final user = User.fromJson({
        'id': '7',
        'name': null,
        'username': 'guest',
        'email': null,
        'address': null,
        'company': null,
      });

      expect(user.id, 7);
      expect(user.name, 'Без імені');
      expect(user.username, 'guest');
      expect(user.email, '');
      expect(user.companyName, '');
      expect(user.address.city, '');
      expect(user.address.formattedAddress, 'Адресу не вказано');
    });

    test('supports round-trip JSON serialization and equality', () {
      final list = jsonDecode(_sampleUsersJson) as List<dynamic>;
      final original = User.fromJson(list.first as Map<String, dynamic>);
      final restored = User.fromJson(original.toJson());

      expect(restored, equals(original));
      expect(restored.hashCode, equals(original.hashCode));
      expect(
        original.address.formattedAddress,
        'Gwenborough, Kulas Light, Apt. 556, 92998-3874',
      );
      expect(original.address.lat, '-37.3159');
      expect(original.address.lng, '81.1496');
    });
  });

  group('UsersRepository', () {
    test('parses 200 OK response with nested Address and writes to cache',
        () async {
      final client = MockClient((request) async {
        expect(
          request.url.toString(),
          'https://jsonplaceholder.typicode.com/users',
        );
        return http.Response(
          _sampleUsersJson,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final prefs = await SharedPreferences.getInstance();
      final repository = UsersRepository(
        client: client,
        preferences: prefs,
      );

      final result = await repository.fetchUsers();

      expect(result.fromCache, isFalse);
      expect(result.cachedAt, isNotNull);
      expect(result.users, hasLength(2));
      expect(result.users.first.name, 'Leanne Graham');
      expect(result.users.first.companyName, 'Romaguera-Crona');
      expect(result.users.first.address.city, 'Gwenborough');
      expect(result.users.first.address.street, 'Kulas Light');
      expect(result.users.first.address.suite, 'Apt. 556');
      expect(result.users.first.address.zipcode, '92998-3874');
      expect(result.users.first.address.lat, '-37.3159');
      expect(result.users.first.address.lng, '81.1496');

      expect(await repository.hasCache(), isTrue);
      expect(prefs.getString(UsersRepository.cacheDataKey), _sampleUsersJson);
      expect(prefs.getString(UsersRepository.cacheTimestampKey), isNotNull);
    });

    test('throws UsersApiException when server returns HTTP 500', () async {
      final client = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final prefs = await SharedPreferences.getInstance();
      final repository = UsersRepository(
        client: client,
        preferences: prefs,
      );

      await expectLater(
        repository.fetchUsers(),
        throwsA(
          isA<UsersApiException>()
              .having((error) => error.statusCode, 'statusCode', 500)
              .having((error) => error.message, 'message', contains('500')),
        ),
      );
    });

    test('default timeout is strictly 5 seconds and falls back to cache on timeout',
        () async {
      expect(UsersRepository.requestTimeout, const Duration(seconds: 5));

      final cachedTimestamp = DateTime(2026, 5, 10, 14, 30);
      SharedPreferences.setMockInitialValues({
        UsersRepository.cacheDataKey: _sampleUsersJson,
        UsersRepository.cacheTimestampKey: cachedTimestamp.toIso8601String(),
      });
      final prefs = await SharedPreferences.getInstance();

      final client = MockClient((request) async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        return http.Response(_sampleUsersJson, 200);
      });

      final repository = UsersRepository(
        client: client,
        preferences: prefs,
        timeout: const Duration(milliseconds: 25),
      );

      final result = await repository.fetchUsers();

      expect(result.fromCache, isTrue);
      expect(result.users, hasLength(2));
      expect(result.cachedAt, cachedTimestamp);
      expect(result.warningMessage, contains('5 с'));
    });

    test('throws UsersApiException on TimeoutException when cache is empty',
        () async {
      final client = MockClient((request) async {
        throw TimeoutException('Request timed out');
      });

      final prefs = await SharedPreferences.getInstance();
      final repository = UsersRepository(
        client: client,
        preferences: prefs,
      );

      await expectLater(
        repository.fetchUsers(),
        throwsA(
          isA<UsersApiException>()
              .having((error) => error.message, 'message', contains('5 с')),
        ),
      );
    });

    test('returns cached users with fromCache == true on offline network failure',
        () async {
      final savedAt = DateTime(2026, 6, 1, 9, 15);
      SharedPreferences.setMockInitialValues({
        UsersRepository.cacheDataKey: _sampleUsersJson,
        UsersRepository.cacheTimestampKey: savedAt.toIso8601String(),
      });
      final prefs = await SharedPreferences.getInstance();

      final client = MockClient((request) async {
        throw http.ClientException('Failed host lookup');
      });

      final repository = UsersRepository(
        client: client,
        preferences: prefs,
      );

      final result = await repository.fetchUsers();

      expect(result.fromCache, isTrue);
      expect(result.users, hasLength(2));
      expect(result.users.last.name, 'Ervin Howell');
      expect(result.users.last.address.city, 'Wisokyburgh');
      expect(result.cachedAt, savedAt);
    });
  });
}
