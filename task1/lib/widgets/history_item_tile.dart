import 'package:flutter/material.dart';

import '../theme/nordic_theme.dart';

class HistoryItemTile extends StatelessWidget {
  const HistoryItemTile({
    super.key,
    required this.index,
    required this.query,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  final int index;
  final String query;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isTop = index == 0;
    final rankLabel = '#${index + 1}';

    return Dismissible(
      key: ValueKey<String>('dismiss_$query'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: NordicColors.dangerTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Видалити',
              style: TextStyle(
                color: NordicColors.danger,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            SizedBox(width: 6),
            Icon(
              Icons.delete_outline_rounded,
              color: NordicColors.danger,
              size: 20,
            ),
          ],
        ),
      ),
      child: Material(
        color: isActive ? NordicColors.indigoTint : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('history_tile_$index'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          hoverColor: NordicColors.canvas,
          splashColor: NordicColors.indigoTint,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isTop ? NordicColors.cobalt : NordicColors.indigoTint,
                    borderRadius: BorderRadius.circular(10),
                    border: isTop
                        ? null
                        : Border.all(color: NordicColors.indigoBorder),
                  ),
                  child: Text(
                    rankLabel,
                    style: TextStyle(
                      color: isTop ? Colors.white : NordicColors.cobalt,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        query,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: NordicColors.ink,
                          fontSize: 15,
                          fontWeight:
                              isTop ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      if (isTop || isActive) ...[
                        const SizedBox(height: 2),
                        Text(
                          isActive ? 'Поточний активний запит' : 'Найновіший запит',
                          style: const TextStyle(
                            color: NordicColors.cobalt,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.north_west_rounded,
                  size: 16,
                  color: isActive
                      ? NordicColors.cobalt
                      : NordicColors.inkMuted.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 4),
                IconButton(
                  key: Key('delete_history_$index'),
                  onPressed: onDelete,
                  tooltip: 'Видалити запит',
                  visualDensity: VisualDensity.compact,
                  splashRadius: 18,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: NordicColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
