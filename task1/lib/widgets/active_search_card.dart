import 'package:flutter/material.dart';

import '../theme/nordic_theme.dart';

class _PreviewArticle {
  const _PreviewArticle({
    required this.title,
    required this.category,
    required this.summary,
  });

  final String title;
  final String category;
  final String summary;
}

class ActiveSearchCard extends StatelessWidget {
  const ActiveSearchCard({
    super.key,
    required this.query,
    required this.searchTime,
    required this.onDismiss,
  });

  final String query;
  final DateTime searchTime;
  final VoidCallback onDismiss;

  static const List<_PreviewArticle> _catalog = [
    _PreviewArticle(
      title: 'Основи Flutter та дерево віджетів',
      category: 'Flutter',
      summary: 'Композиція інтерфейсу, StatefulWidget та оптимізація перемальовування.',
    ),
    _PreviewArticle(
      title: 'Збереження даних із SharedPreferences',
      category: 'Сховище',
      summary: 'Локальне зберігання пар ключ-значення та списків рядків між запусками.',
    ),
    _PreviewArticle(
      title: 'Асинхронне програмування в Dart',
      category: 'Dart',
      summary: 'Робота з Future, async та await для швидких і чутливих інтерфейсів.',
    ),
    _PreviewArticle(
      title: 'Модульне та віджет-тестування',
      category: 'Тестування',
      summary: 'Ізольована перевірка сервісів і сценаріїв користувача за допомогою flutter_test.',
    ),
    _PreviewArticle(
      title: 'Адаптивний дизайн для Web і Mobile',
      category: 'UI/UX',
      summary: 'Обмеження ширини контенту, контрастна типографіка та чиста сітка.',
    ),
  ];

  List<_PreviewArticle> _matchingArticles() {
    final needle = query.toLowerCase();
    return _catalog.where((article) {
      return article.title.toLowerCase().contains(needle) ||
          article.category.toLowerCase().contains(needle) ||
          article.summary.toLowerCase().contains(needle);
    }).toList();
  }

  String _formatTime(DateTime time) {
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    final seconds = time.second.toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matchingArticles();

    return Container(
      key: const Key('active_search_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: NordicColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: NordicColors.indigoBorder),
        boxShadow: [
          BoxShadow(
            color: NordicColors.cobalt.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: NordicColors.indigoTint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 15,
                      color: NordicColors.cobalt,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Активний запит',
                      style: TextStyle(
                        color: NordicColors.cobalt,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _formatTime(searchTime),
                style: const TextStyle(
                  color: NordicColors.inkMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onDismiss,
                tooltip: 'Сховати результат',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: NordicColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            query,
            style: const TextStyle(
              color: NordicColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),
          if (matches.isNotEmpty) ...[
            Text(
              'Швидкий перегляд збігів (${matches.length}):',
              style: const TextStyle(
                color: NordicColors.inkSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...matches.take(2).map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: NordicColors.canvas,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NordicColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: NordicColors.indigoTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.category,
                        style: const TextStyle(
                          color: NordicColors.cobalt,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              color: NordicColors.ink,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.summary,
                            style: const TextStyle(
                              color: NordicColors.inkMuted,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: NordicColors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: NordicColors.border),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: NordicColors.cobalt,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Пошук виконано, запит піднято на початок історії.',
                      style: TextStyle(
                        color: NordicColors.inkSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
