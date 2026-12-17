import 'package:flutter/material.dart';

import '../services/search_history_service.dart';
import '../theme/studio_theme.dart';

class SearchHistoryScreen extends StatefulWidget {
  final SearchHistoryService? service;
  final bool embedded;

  const SearchHistoryScreen({
    super.key,
    this.service,
    this.embedded = false,
  });

  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  late final SearchHistoryService _service;
  final TextEditingController _controller = TextEditingController();
  List<String> _history = [];
  bool _loading = true;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SearchHistoryService();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final items = await _service.getAll();
    if (!mounted) return;
    setState(() {
      _history = items;
      _loading = false;
    });
  }

  Future<void> _submitQuery([String? customQuery]) async {
    final raw = customQuery ?? _controller.text;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _statusMessage = 'Порожній запит проігноровано';
      });
      return;
    }

    final updated = await _service.add(trimmed);
    if (!mounted) return;
    _controller.clear();
    setState(() {
      _history = updated;
      _statusMessage = 'Збережено запит: $trimmed';
    });
  }

  Future<void> _removeItem(String query) async {
    final updated = await _service.remove(query);
    if (!mounted) return;
    setState(() {
      _history = updated;
      _statusMessage = 'Видалено з історії: $query';
    });
  }

  Future<void> _clearAll() async {
    final updated = await _service.clear();
    if (!mounted) return;
    setState(() {
      _history = updated;
      _statusMessage = 'Історію пошуку очищено';
    });
  }

  Widget _buildBody() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: StudioColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.search_rounded,
                        color: StudioColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Історія пошуку',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: StudioColors.espresso,
                            ),
                          ),
                          Text(
                            'До 10 унікальних запитів у SharedPreferences',
                            style: TextStyle(
                              fontSize: 12,
                              color: StudioColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: StudioColors.canvas,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: StudioColors.border),
                      ),
                      child: Text(
                        '${_history.length} / ${SearchHistoryService.maxItems}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: StudioColors.espresso,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('search_input_field'),
                        controller: _controller,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _submitQuery(),
                        decoration: const InputDecoration(
                          hintText: 'Введіть пошуковий запит...',
                          prefixIcon: Icon(
                            Icons.manage_search_rounded,
                            color: StudioColors.muted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      key: const Key('search_submit_button'),
                      onPressed: () => _submitQuery(),
                      child: const Text('Пошук'),
                    ),
                  ],
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: StudioColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _statusMessage!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: StudioColors.espresso,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Останні запити',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: StudioColors.espresso,
              ),
            ),
            if (_history.isNotEmpty)
              TextButton.icon(
                key: const Key('clear_history_button'),
                onPressed: _clearAll,
                icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                label: const Text('Очистити'),
                style: TextButton.styleFrom(
                  foregroundColor: StudioColors.crimson,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_history.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Column(
                children: [
                  Icon(
                    Icons.history_toggle_off_rounded,
                    size: 40,
                    color: StudioColors.muted.withValues(alpha: 0.65),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Історія пошуку порожня',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: StudioColors.espresso,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Введіть запит вище та натисніть Пошук',
                    style: TextStyle(fontSize: 13, color: StudioColors.muted),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: ListView.separated(
              key: const Key('search_history_list'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _history.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                color: StudioColors.border,
              ),
              itemBuilder: (context, index) {
                final item = _history[index];
                return ListTile(
                  key: ValueKey('history_item_$index'),
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: StudioColors.primarySoft,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: StudioColors.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    item,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: StudioColors.espresso,
                    ),
                  ),
                  subtitle: index == 0
                      ? const Text(
                          'Останній запит',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: StudioColors.sage,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                  onTap: () => _submitQuery(item),
                  trailing: IconButton(
                    tooltip: 'Видалити запит',
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 19,
                      color: StudioColors.muted,
                    ),
                    onPressed: () => _removeItem(item),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return _buildBody();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Пошук та історія'),
      ),
      body: _buildBody(),
    );
  }
}
