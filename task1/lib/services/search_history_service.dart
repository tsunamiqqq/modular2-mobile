import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  SearchHistoryService({this._preferences});

  static const String storageKey = 'search_history_entries';
  static const int maxEntries = 10;

  SharedPreferences? _preferences;

  static Future<SearchHistoryService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SearchHistoryService(preferences: prefs);
  }

  Future<SharedPreferences> _resolvePreferences() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<void> add(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) {
      return;
    }
    final prefs = await _resolvePreferences();
    final items = List<String>.from(
      prefs.getStringList(storageKey) ?? const <String>[],
    );
    items.remove(normalized);
    items.insert(0, normalized);
    if (items.length > maxEntries) {
      items.removeRange(maxEntries, items.length);
    }
    await prefs.setStringList(storageKey, items);
  }

  Future<List<String>> getAll() async {
    final prefs = await _resolvePreferences();
    final stored = prefs.getStringList(storageKey) ?? const <String>[];
    if (stored.length <= maxEntries) {
      return List<String>.from(stored);
    }
    return List<String>.from(stored.take(maxEntries));
  }

  Future<void> remove(String query) async {
    final prefs = await _resolvePreferences();
    final items = List<String>.from(
      prefs.getStringList(storageKey) ?? const <String>[],
    );
    items.remove(query);
    await prefs.setStringList(storageKey, items);
  }

  Future<void> clear() async {
    final prefs = await _resolvePreferences();
    await prefs.setStringList(storageKey, const <String>[]);
  }
}
