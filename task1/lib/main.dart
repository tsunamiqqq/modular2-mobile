import 'package:flutter/material.dart';

import 'screens/search_history_screen.dart';
import 'services/search_history_service.dart';
import 'theme/nordic_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final historyService = await SearchHistoryService.create();
  runApp(SearchHistoryApp(historyService: historyService));
}

class SearchHistoryApp extends StatelessWidget {
  const SearchHistoryApp({super.key, this.historyService});

  final SearchHistoryService? historyService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Історія пошуку',
      debugShowCheckedModeBanner: false,
      theme: NordicTheme.light(),
      home: SearchHistoryScreen(historyService: historyService),
    );
  }
}
