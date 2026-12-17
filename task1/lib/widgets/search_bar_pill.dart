import 'package:flutter/material.dart';

import '../theme/nordic_theme.dart';

class SearchBarPill extends StatefulWidget {
  const SearchBarPill({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.onChanged,
    required this.onClearInput,
    required this.hasText,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmitted;
  final ValueChanged<String> onChanged;
  final VoidCallback onClearInput;
  final bool hasText;

  @override
  State<SearchBarPill> createState() => _SearchBarPillState();
}

class _SearchBarPillState extends State<SearchBarPill> {
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant SearchBarPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChange);
      widget.focusNode.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChange);
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {
        _isFocused = widget.focusNode.hasFocus;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
      decoration: BoxDecoration(
        color: NordicColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: _isFocused ? NordicColors.cobalt : NordicColors.border,
          width: _isFocused ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _isFocused
                ? NordicColors.cobalt.withValues(alpha: 0.14)
                : NordicColors.ink.withValues(alpha: 0.05),
            blurRadius: _isFocused ? 20 : 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            color: _isFocused ? NordicColors.cobalt : NordicColors.inkMuted,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              key: const Key('search_input_field'),
              controller: widget.controller,
              focusNode: widget.focusNode,
              textInputAction: TextInputAction.search,
              onChanged: widget.onChanged,
              onSubmitted: (_) => widget.onSubmitted(),
              style: const TextStyle(
                color: NordicColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                hintText: 'Введіть пошуковий запит...',
                hintStyle: TextStyle(
                  color: NordicColors.inkMuted,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (widget.hasText)
            IconButton(
              key: const Key('clear_input_button'),
              onPressed: widget.onClearInput,
              tooltip: 'Очистити поле',
              icon: const Icon(
                Icons.close_rounded,
                size: 19,
                color: NordicColors.inkMuted,
              ),
              splashRadius: 18,
            ),
          const SizedBox(width: 4),
          FilledButton.icon(
            key: const Key('search_submit_button'),
            onPressed: widget.onSubmitted,
            style: FilledButton.styleFrom(
              backgroundColor: NordicColors.cobalt,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text(
              'Пошук',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
