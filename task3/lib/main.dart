import 'package:flutter/material.dart';

import 'screens/users_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const UsersOfflineApp());
}

class UsersOfflineApp extends StatelessWidget {
  const UsersOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Користувачі — Мережа та Офлайн',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const UsersScreen(),
    );
  }
}
