import 'package:flutter/material.dart';
import '../models/part.dart';

class PartCard extends StatelessWidget {
  final Part part;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showCheckbox;
  final bool checked;

  const PartCard({
    super.key,
    required this.part,
    this.onDelete,
    this.onTap,
    this.onLongPress,
    this.showCheckbox = false,
    this.checked = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      color: checked ? cs.primaryContainer.withValues(alpha: 0.3) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: checked
            ? BorderSide(color: cs.primary.withValues(alpha: 0.4))
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (showCheckbox) ...[
                Icon(
                  checked ? Icons.check_circle : Icons.circle_outlined,
                  color: checked ? cs.primary : cs.onSurfaceVariant,
                  size: 22,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(part.name,
                    style: TextStyle(color: cs.onSurface, fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
              Text('¥${part.price}',
                  style: TextStyle(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16)),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  color: cs.onSurfaceVariant,
                  iconSize: 20,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
