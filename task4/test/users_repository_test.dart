import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:task4_tests_suite/models/user.dart';
import 'package:task4_tests_suite/repositories/users_repository.dart';

void main() {
  group('UsersRepository tests with MockClient', () {
    test('returns parsed List<User> with nested Address on HTTP 200', () async {
      Uri? capturedUri;
      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        final body = jsonEncode([
          {
            'id': 1,
            'name': 'Leanne Graham',
            'username': 'Bret',
            'email': 'Sincere@april.biz',
            'phone': '1-770-736-8031 x56442',
            'website': 'hildegard.org',
            'address': {
              'street': 'Kulas Light',
              'suite': 'Apt. 556',
              'city': 'Gwenborough',
              'zipcode': '92998-3874',
            },
          },
          {
            'id': 2,
            'name': 'Ervin Howell',
            'username': 'Antonette',
            'email': 'Shanna@melissa.tv',
            'phone': '010-692-6593 x09125',
            'website': 'anastasia.net',
            'address': {
              'street': 'Victor Plains',
              'suite': 'Suite 879',
              'city': 'Wisokyburgh',
              'zipcode': '90566-7771',
            },
          },
        ]);
        return http.Response(
          body,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repository = UsersRepository(client: mockClient);
      addTearDown(repository.dispose);

      final users = await repository.fetchUsers();

      expect(capturedUri, UsersRepository.defaultEndpoint);
      expect(users, hasLength(2));
      expect(users.first, isA<User>());
      expect(users.first.id, 1);
      expect(users.first.name, 'Leanne Graham');
      expect(users.first.username, 'Bret');
      expect(users.first.email, 'Sincere@april.biz');
      expect(users.first.address.street, 'Kulas Light');
      expect(users.first.address.suite, 'Apt. 556');
      expect(users.first.address.city, 'Gwenborough');
      expect(users.first.address.zipcode, '92998-3874');
      expect(users[1].name, 'Ervin Howell');
      expect(users[1].address.city, 'Wisokyburgh');
    });

    test('throws UsersHttpException with statusCode 500 on HTTP 500', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final repository = UsersRepository(client: mockClient);
      addTearDown(repository.dispose);

      await expectLater(
        repository.fetchUsers(),
        throwsA(
          isA<UsersHttpException>().having(
            (e) => e.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });

    test('throws UsersHttpException with statusCode 404 on HTTP 404', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      final repository = UsersRepository(client: mockClient);
      addTearDown(repository.dispose);

      await expectLater(
        repository.fetchUsers(),
        throwsA(
          isA<UsersHttpException>().having(
            (e) => e.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });
  });
}
