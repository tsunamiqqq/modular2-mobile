import 'package:flutter/material.dart';

import 'repositories/notes_repository.dart';
import 'screens/notes_screen.dart';
import 'theme/editorial_theme.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, this.repository});

  final NotesRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Нотатки у файлі',
      debugShowCheckedModeBanner: false,
      theme: buildEditorialTheme(),
      home: NotesScreen(repository: repository ?? NotesRepository()),
    );
  }
}
