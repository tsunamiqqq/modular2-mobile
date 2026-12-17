import 'notes_file_store_web.dart'
    if (dart.library.io) 'notes_file_store_io.dart'
    as platform_store;

abstract class NotesFileStore {
  Future<String?> readContent();

  Future<void> writeContent(String content);

  Future<void> deleteFile();

  Future<String> describeLocation();
}

NotesFileStore createPlatformNotesFileStore({String fileName = 'notes.json'}) {
  return platform_store.createPlatformNotesFileStore(fileName: fileName);
}
