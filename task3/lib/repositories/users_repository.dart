import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

class UsersApiException implements Exception {
  const UsersApiException(
    this.message, {
    this.statusCode,
    this.cause,
  });

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => message;
}

class UsersFetchResult {
  const UsersFetchResult({
    required this.users,
    required this.fromCache,
    this.cachedAt,
    this.warningMessage,
  });

  final List<User> users;
  final bool fromCache;
  final DateTime? cachedAt;
  final String? warningMessage;
}

class _CachedPayload {
  const _CachedPayload({
    required this.users,
    required this.cachedAt,
  });

  final List<User> users;
  final DateTime? cachedAt;
}

class UsersRepository {
  UsersRepository({
    http.Client? client,
    this._preferences,
    Uri? endpoint,
    this._timeout,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _endpoint = endpoint ?? Uri.parse(endpointUrl);

  static const String endpointUrl = 'https://jsonplaceholder.typicode.com/users';
  static const Duration requestTimeout = Duration(seconds: 5);
  static const String cacheDataKey = 'cached_users_json_v1';
  static const String cacheTimestampKey = 'cached_users_timestamp_v1';

  final http.Client _client;
  final bool _ownsClient;
  SharedPreferences? _preferences;
  final Uri _endpoint;
  final Duration? _timeout;

  Future<SharedPreferences> _getPreferences() async {
    final existing = _preferences;
    if (existing != null) {
      return existing;
    }
    final loaded = await SharedPreferences.getInstance();
    _preferences = loaded;
    return loaded;
  }

  Future<UsersFetchResult> fetchUsers({
    bool simulateOffline = false,
    bool simulateEmpty = false,
    bool simulateError = false,
  }) async {
    if (simulateError) {
      throw const UsersApiException(
        'Змодельована помилка сервера: код відповіді HTTP 503.',
        statusCode: 503,
      );
    }

    if (simulateEmpty) {
      return const UsersFetchResult(
        users: [],
        fromCache: false,
      );
    }

    if (simulateOffline) {
      return _fallbackToCache(
        warningMessage: 'Офлайн-режим: показано кешовані дані.',
        emptyCacheError:
            'Офлайн-режим активний, але локальний кеш порожній. Перемкніться в онлайн для завантаження даних.',
      );
    }

    try {
      final response = await _client
          .get(
            _endpoint,
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(_timeout ?? const Duration(seconds: 5));

      if (response.statusCode != 200) {
        throw UsersApiException(
          'Сервер повернув помилку HTTP ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }

      final users = _decodeUsers(response.body);
      final savedAt = await _writeCache(response.body);
      return UsersFetchResult(
        users: users,
        fromCache: false,
        cachedAt: savedAt,
      );
    } on UsersApiException {
      rethrow;
    } on FormatException catch (error) {
      throw UsersApiException(
        'Некоректний формат JSON у відповіді сервера.',
        cause: error,
      );
    } on TimeoutException catch (error) {
      return _fallbackToCache(
        warningMessage:
            'Перевищено час очікування (5 с). Показано кешовані дані.',
        emptyCacheError:
            'Перевищено час очікування відповіді сервера (5 с). Перевірте підключення та спробуйте знову.',
        cause: error,
      );
    } on http.ClientException catch (error) {
      return _fallbackToCache(
        warningMessage:
            'Немає з\'єднання з сервером. Показано кешовані дані.',
        emptyCacheError:
            'Помилка мережі: не вдалося підключитися до сервера, а локальний кеш відсутній.',
        cause: error,
      );
    } catch (error) {
      return _fallbackToCache(
        warningMessage:
            'Мережа недоступна. Показано збережені кешовані дані.',
        emptyCacheError:
            'Не вдалося завантажити користувачів через помилку мережі.',
        cause: error,
      );
    }
  }

  Future<UsersFetchResult> _fallbackToCache({
    required String warningMessage,
    required String emptyCacheError,
    Object? cause,
  }) async {
    final cached = await _readCache();
    if (cached != null) {
      return UsersFetchResult(
        users: cached.users,
        fromCache: true,
        cachedAt: cached.cachedAt,
        warningMessage: warningMessage,
      );
    }
    throw UsersApiException(emptyCacheError, cause: cause);
  }

  List<User> _decodeUsers(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('Expected JSON array of users.');
    }
    final users = <User>[];
    for (final item in decoded) {
      if (item is Map) {
        users.add(User.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return users;
  }

  Future<DateTime> _writeCache(String rawJson) async {
    final now = DateTime.now();
    final prefs = await _getPreferences();
    await prefs.setString(cacheDataKey, rawJson);
    await prefs.setString(cacheTimestampKey, now.toIso8601String());
    return now;
  }

  Future<_CachedPayload?> _readCache() async {
    final prefs = await _getPreferences();
    final rawJson = prefs.getString(cacheDataKey);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return null;
    }
    try {
      final users = _decodeUsers(rawJson);
      final rawTimestamp = prefs.getString(cacheTimestampKey);
      final cachedAt =
          rawTimestamp != null ? DateTime.tryParse(rawTimestamp) : null;
      return _CachedPayload(users: users, cachedAt: cachedAt);
    } on FormatException {
      return null;
    }
  }

  Future<bool> hasCache() async {
    final prefs = await _getPreferences();
    final rawJson = prefs.getString(cacheDataKey);
    return rawJson != null && rawJson.trim().isNotEmpty;
  }

  Future<DateTime?> getCacheTimestamp() async {
    final prefs = await _getPreferences();
    final rawTimestamp = prefs.getString(cacheTimestampKey);
    return rawTimestamp != null ? DateTime.tryParse(rawTimestamp) : null;
  }

  Future<void> clearCache() async {
    final prefs = await _getPreferences();
    await prefs.remove(cacheDataKey);
    await prefs.remove(cacheTimestampKey);
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
