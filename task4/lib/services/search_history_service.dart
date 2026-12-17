import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const String storageKey = 'task4_search_history';
  static const int maxItems = 10;

  final Future<SharedPreferences> Function() _prefsLoader;

  SearchHistoryService({
    Future<SharedPreferences> Function()? prefsLoader,
  }) : _prefsLoader = prefsLoader ?? SharedPreferences.getInstance;

  Future<List<String>> getAll() async {
    final prefs = await _prefsLoader();
    final stored = prefs.getStringList(storageKey) ?? const <String>[];
    return List<String>.from(stored);
  }

  Future<List<String>> add(String rawQuery) async {
    final trimmed = rawQuery.trim();
    final current = await getAll();
    if (trimmed.isEmpty) {
      return current;
    }

    final normalized = trimmed.toLowerCase();
    current.removeWhere((item) => item.toLowerCase() == normalized);
    current.insert(0, trimmed);

    if (current.length > maxItems) {
      current.removeRange(maxItems, current.length);
    }

    final prefs = await _prefsLoader();
    await prefs.setStringList(storageKey, current);
    return current;
  }

  Future<List<String>> remove(String query) async {
    final current = await getAll();
    current.removeWhere((item) => item == query);
    final prefs = await _prefsLoader();
    await prefs.setStringList(storageKey, current);
    return current;
  }

  Future<List<String>> clear() async {
    final prefs = await _prefsLoader();
    await prefs.remove(storageKey);
    return <String>[];
  }
}
