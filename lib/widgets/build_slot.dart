import 'package:flutter/material.dart';

String categoryIconAsset(String category) {
  const map = {
    'CPU': 'cpu',
    '主板': '主板',
    '散热': '散热',
    '内存': '内存',
    '硬盘': '硬盘',
    '显卡': '显卡',
    '电源': '电源',
    '机箱': '机箱',
    '风扇': '风扇',
    '显示器': '显示器',
    '配件': '配件',
  };
  return '图标库/${map[category] ?? category}.png';
}

class BuildSlot extends StatelessWidget {
  final String category;
  final String? partName;
  final int? partPrice;
  final VoidCallback onSelect;
  final VoidCallback? onRemove;

  const BuildSlot({
    super.key,
    required this.category,
    required this.partName,
    required this.partPrice,
    required this.onSelect,
    this.onRemove,
  });

  bool get _hasSelection => partName != null;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cardColor = _hasSelection ? cs.primaryContainer : cs.surface;

    return Card(
      color: cardColor,
      elevation: _hasSelection ? 2 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: _hasSelection
            ? BorderSide(color: cs.primary.withValues(alpha: 0.3))
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Image.asset(
              categoryIconAsset(category),
              width: 28,
              height: 28,
              color: _hasSelection ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: _hasSelection ? cs.onSurface : cs.onSurfaceVariant,
                      )),
                  const SizedBox(height: 2),
                  if (_hasSelection)
                    Text(partName!,
                        style: TextStyle(color: cs.primary, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis)
                  else
                    Text('未选择',
                        style: TextStyle(
                            color: cs.onSurfaceVariant.withValues(alpha: 0.5))),
                ],
              ),
            ),
            if (_hasSelection)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text('¥$partPrice',
                    style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16)),
              ),
            if (_hasSelection)
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close, size: 18),
                color: cs.onSurfaceVariant,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            IconButton(
              onPressed: onSelect,
              icon: Icon(
                  _hasSelection ? Icons.swap_horiz : Icons.add_circle_outline,
                  size: 22),
              color: cs.primary,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        ),
      ),
    );
  }
}
