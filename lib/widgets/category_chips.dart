import 'package:flutter/material.dart';

class CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final category = isAll ? null : categories[index - 1];
          final isSelected = selected == category;

          return FilterChip(
            label: Text(isAll ? '全部' : category!),
            selected: isSelected,
            onSelected: (_) => onSelected(category),
            selectedColor: cs.primaryContainer,
            checkmarkColor: cs.primary,
            labelStyle: TextStyle(
              color: isSelected ? cs.primary : cs.onSurfaceVariant,
              fontSize: 13,
            ),
            side: BorderSide(
              color: isSelected
                  ? cs.primary.withValues(alpha: 0.3)
                  : cs.outline,
            ),
            backgroundColor: cs.surface,
            visualDensity: VisualDensity.compact,
          );
        },
      ),
    );
  }
}
