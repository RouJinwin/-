import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const SearchBarWidget({
    super.key,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: TextField(
        controller: TextEditingController(text: query),
        onChanged: onChanged,
        style: TextStyle(color: cs.onSurface),
        cursorColor: cs.primary,
        decoration: InputDecoration(
          hintText: '搜索配件...',
          hintStyle: TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.6)),
          prefixIcon: Icon(Icons.search, size: 20, color: cs.onSurfaceVariant),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  onPressed: onClear,
                  icon: Icon(Icons.clear, size: 18, color: cs.onSurfaceVariant),
                  visualDensity: VisualDensity.compact,
                )
              : null,
          filled: true,
          fillColor: cs.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
