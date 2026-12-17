import 'package:shared_preferences/shared_preferences.dart';

import 'notes_file_store.dart';

class WebNotesFileStore implements NotesFileStore {
  WebNotesFileStore({this.fileName = 'notes.json'});

  final String fileName;

  String get _storageKey => 'task2_file_notes_$fileName';

  @override
  Future<String?> readContent() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_storageKey);
  }

  @override
  Future<void> writeContent(String content) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, content);
  }

  @override
  Future<void> deleteFile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  @override
  Future<String> describeLocation() async {
    return 'localStorage/$fileName';
  }
}

NotesFileStore createPlatformNotesFileStore({String fileName = 'notes.json'}) {
  return WebNotesFileStore(fileName: fileName);
}
