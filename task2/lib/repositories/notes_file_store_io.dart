import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'notes_file_store.dart';

class IoNotesFileStore implements NotesFileStore {
  IoNotesFileStore({
    Future<Directory> Function()? directoryProvider,
    this.fileName = 'notes.json',
  }) : _directoryProvider =
           directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;
  final String fileName;

  Future<File> _resolveFile() async {
    final Directory directory = await _directoryProvider();
    final String separator = Platform.pathSeparator;
    final String normalizedDir = directory.path.endsWith(separator)
        ? directory.path
        : '${directory.path}$separator';
    return File('$normalizedDir$fileName');
  }

  @override
  Future<String?> readContent() async {
    final File file = await _resolveFile();
    if (!await file.exists()) {
      return null;
    }
    return file.readAsString();
  }

  @override
  Future<void> writeContent(String content) async {
    final File file = await _resolveFile();
    await file.parent.create(recursive: true);
    await file.writeAsString(content, flush: true);
  }

  @override
  Future<void> deleteFile() async {
    final File file = await _resolveFile();
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<String> describeLocation() async {
    final File file = await _resolveFile();
    return file.path;
  }
}

NotesFileStore createPlatformNotesFileStore({String fileName = 'notes.json'}) {
  return IoNotesFileStore(fileName: fileName);
}
