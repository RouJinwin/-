import 'package:flutter/material.dart';

class PriceBar extends StatelessWidget {
  final int totalPrice;
  final int selectedCount;
  final VoidCallback onExport;

  const PriceBar({
    super.key,
    required this.totalPrice,
    required this.selectedCount,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border:
            Border(top: BorderSide(color: cs.outlineVariant, width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('总价',
                    style:
                        TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                const SizedBox(height: 2),
                Text('已选 $selectedCount 项',
                    style: TextStyle(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                        fontSize: 11)),
              ],
            ),
            const Spacer(),
            Text('¥$totalPrice',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.bold,
                    )),
            const SizedBox(width: 12),
            FilledButton.tonalIcon(
              onPressed: onExport,
              icon: const Icon(Icons.ios_share, size: 18),
              label: const Text('导出'),
            ),
          ],
        ),
      ),
    );
  }
}
