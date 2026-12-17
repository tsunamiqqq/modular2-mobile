import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user.dart';

class UsersHttpException implements Exception {
  final int statusCode;
  final String message;

  const UsersHttpException(this.statusCode, this.message);

  @override
  String toString() => 'UsersHttpException($statusCode): $message';
}

class UsersRepository {
  static final Uri defaultEndpoint = Uri.https(
    'jsonplaceholder.typicode.com',
    '/users',
  );

  final http.Client _client;
  final Duration timeout;
  final Uri endpoint;

  UsersRepository({
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
    Uri? endpoint,
  })  : _client = client ?? http.Client(),
        endpoint = endpoint ?? defaultEndpoint;

  Future<List<User>> fetchUsers() async {
    final response = await _client
        .get(
          endpoint,
          headers: const {'Accept': 'application/json'},
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw UsersHttpException(
        response.statusCode,
        'Сервер повернув статус HTTP ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Очікувався JSON-масив користувачів');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(User.fromJson)
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
