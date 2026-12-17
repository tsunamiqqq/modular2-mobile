import 'package:flutter/material.dart';

import '../services/search_history_service.dart';
import '../theme/nordic_theme.dart';
import '../widgets/active_search_card.dart';
import '../widgets/history_item_tile.dart';
import '../widgets/search_bar_pill.dart';

class SearchHistoryScreen extends StatefulWidget {
  const SearchHistoryScreen({super.key, this.historyService});

  final SearchHistoryService? historyService;

  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  late final SearchHistoryService _service;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<String> _history = const <String>[];
  bool _isLoading = true;
  bool _showEmptyFeedback = false;
  String? _activeQuery;
  DateTime? _lastSearchTime;

  @override
  void initState() {
    super.initState();
    _service = widget.historyService ?? SearchHistoryService();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final items = await _service.getAll();
    if (!mounted) {
      return;
    }
    setState(() {
      _history = items;
      _isLoading = false;
    });
  }

  Future<void> _submitSearch([String? overrideQuery]) async {
    final raw = overrideQuery ?? _controller.text;
    final normalized = raw.trim();

    if (normalized.isEmpty) {
      setState(() {
        _showEmptyFeedback = true;
      });
      _focusNode.requestFocus();
      return;
    }

    _controller.value = TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );

    await _service.add(normalized);
    final updated = await _service.getAll();

    if (!mounted) {
      return;
    }

    setState(() {
      _history = updated;
      _activeQuery = normalized;
      _lastSearchTime = DateTime.now();
      _showEmptyFeedback = false;
    });
  }

  Future<void> _removeItem(String query) async {
    await _service.remove(query);
    final updated = await _service.getAll();

    if (!mounted) {
      return;
    }

    setState(() {
      _history = updated;
      if (_activeQuery == query) {
        _activeQuery = null;
        _lastSearchTime = null;
      }
    });
  }

  Future<void> _confirmClearAll() async {
    if (_history.isEmpty) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Очистити всю історію?'),
          content: const Text(
            'Усі збережені пошукові запити буде видалено з локального сховища.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Скасувати',
                style: TextStyle(color: NordicColors.inkSecondary),
              ),
            ),
            FilledButton(
              key: const Key('confirm_clear_all_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: NordicColors.danger,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Очистити'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _service.clear();
    final updated = await _service.getAll();

    if (!mounted) {
      return;
    }

    setState(() {
      _history = updated;
      _activeQuery = null;
      _lastSearchTime = null;
    });
  }

  void _clearInput() {
    _controller.clear();
    setState(() {
      _showEmptyFeedback = false;
    });
    _focusNode.requestFocus();
  }

  void _onInputChanged(String value) {
    setState(() {
      if (_showEmptyFeedback && value.trim().isNotEmpty) {
        _showEmptyFeedback = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NordicColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 22),
                  SearchBarPill(
                    controller: _controller,
                    focusNode: _focusNode,
                    onSubmitted: _submitSearch,
                    onChanged: _onInputChanged,
                    onClearInput: _clearInput,
                    hasText: _controller.text.isNotEmpty,
                  ),
                  if (_showEmptyFeedback) ...[
                    const SizedBox(height: 10),
                    _buildEmptyQueryFeedback(),
                  ],
                  if (_activeQuery != null && _lastSearchTime != null) ...[
                    const SizedBox(height: 18),
                    ActiveSearchCard(
                      query: _activeQuery!,
                      searchTime: _lastSearchTime!,
                      onDismiss: () {
                        setState(() {
                          _activeQuery = null;
                          _lastSearchTime = null;
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 22),
                  _buildHistorySection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: NordicColors.indigoTint,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: NordicColors.indigoBorder),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bookmarks_outlined,
                size: 15,
                color: NordicColors.cobalt,
              ),
              SizedBox(width: 6),
              Text(
                'Локальне збереження запитів',
                style: TextStyle(
                  color: NordicColors.cobalt,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Історія пошуку',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        const Text(
          'Вводьте запити, повертайтеся до останніх 10 пошуків одним натисканням та керуйте списком без дублікатів.',
          style: TextStyle(
            color: NordicColors.inkSecondary,
            fontSize: 14.5,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyQueryFeedback() {
    return Container(
      key: const Key('empty_query_feedback'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: NordicColors.warningTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NordicColors.warningBorder),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: NordicColors.warning,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Введіть хоча б один символ, щоб зберегти запит в історії.',
              style: TextStyle(
                color: NordicColors.warning,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: NordicColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: NordicColors.border),
        boxShadow: [
          BoxShadow(
            color: NordicColors.ink.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.history_rounded,
                    color: NordicColors.cobalt,
                    size: 21,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Останні запити',
                    style: TextStyle(
                      color: NordicColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    key: const Key('history_count_badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: NordicColors.indigoTint,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: NordicColors.indigoBorder),
                    ),
                    child: Text(
                      '${_history.length} / ${SearchHistoryService.maxEntries}',
                      style: const TextStyle(
                        color: NordicColors.cobalt,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                key: const Key('clear_all_button'),
                onPressed: _history.isEmpty ? null : _confirmClearAll,
                style: TextButton.styleFrom(
                  foregroundColor: NordicColors.danger,
                  disabledForegroundColor:
                      NordicColors.inkMuted.withValues(alpha: 0.45),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: const Text(
                  'Очистити все',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: NordicColors.border),
          const SizedBox(height: 12),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: NordicColors.cobalt,
                ),
              ),
            )
          else if (_history.isEmpty)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _history.length,
              separatorBuilder: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Divider(height: 1, color: NordicColors.border),
              ),
              itemBuilder: (context, index) {
                final query = _history[index];
                return HistoryItemTile(
                  index: index,
                  query: query,
                  isActive: _activeQuery == query,
                  onTap: () => _submitSearch(query),
                  onDelete: () => _removeItem(query),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      key: const Key('empty_history_state'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: NordicColors.canvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NordicColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: NordicColors.indigoTint,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: NordicColors.indigoBorder),
            ),
            child: const Icon(
              Icons.manage_search_rounded,
              size: 30,
              color: NordicColors.cobalt,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Історія пошуку порожня',
            style: TextStyle(
              color: NordicColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Введіть перший запит у полі вище — він автоматично збережеться тут та залишиться після перезапуску.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: NordicColors.inkMuted,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
