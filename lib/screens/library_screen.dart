import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/part_provider.dart';
import '../models/part.dart';
import '../widgets/part_card.dart';
import '../widgets/category_chips.dart';
import '../widgets/search_bar_widget.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _selectedIds = <int>{};

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('配件库'),
        actions: [
          // 排序按钮
          Consumer<PartProvider>(
            builder: (_, provider, __) => IconButton(
              icon: Icon(provider.sortByPrice
                  ? Icons.sort
                  : Icons.sort_outlined),
              onPressed: () => provider.toggleSort(),
              tooltip: provider.sortByPrice ? '取消排序' : '按价格排序',
            ),
          ),
          // 添加配件
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditDialog(context),
            tooltip: '添加配件',
          ),
          // 多选删除
          if (_selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _batchDelete(context),
              tooltip: '删除选中',
            ),
        ],
      ),
      body: Consumer<PartProvider>(
        builder: (context, provider, _) {
          final grouped = provider.groupedParts;
          const categories = PartProvider.categories;

          if (provider.allParts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 64, color: cs.onSurface.withValues(alpha: 0.1)),
                  const SizedBox(height: 16),
                  Text('配件库为空',
                      style: TextStyle(
                          fontSize: 18, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Text('请先在"导入"页面导入配件数据',
                      style: TextStyle(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.6))),
                ],
              ),
            );
          }

          return Column(
            children: [
              // 多选顶部栏
              if (_selectedIds.isNotEmpty)
                Container(
                  color: cs.primaryContainer.withValues(alpha: 0.3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Text('已选 ${_selectedIds.length} 项',
                          style: TextStyle(color: cs.primary)),
                      const Spacer(),
                      TextButton(
                          onPressed: () => setState(() => _selectedIds.clear()),
                          child: const Text('取消')),
                    ],
                  ),
                ),
              SearchBarWidget(
                query: provider.searchQuery,
                onChanged: provider.setSearchQuery,
                onClear: () => provider.setSearchQuery(''),
              ),
              CategoryChips(
                categories: categories,
                selected: provider.filterCategory,
                onSelected: provider.setFilterCategory,
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildGroupedList(context, grouped, provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    Map<String, List<Part>> grouped,
    PartProvider provider,
  ) {
    final cs = Theme.of(context).colorScheme;

    if (grouped.isEmpty && provider.searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off,
                size: 48, color: cs.onSurface.withValues(alpha: 0.1)),
            const SizedBox(height: 12),
            Text('未找到匹配的配件',
                style: TextStyle(color: cs.onSurfaceVariant)),
          ],
        ),
      );
    }

    final entries = grouped.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final category = entry.key;
        final parts = entry.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(category,
                        style: TextStyle(
                            color: cs.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                  Text('${parts.length} 个',
                      style: TextStyle(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                          fontSize: 13)),
                ],
              ),
            ),
            ...parts.map((part) {
                  final isSelected = _selectedIds.contains(part.id);
                  final inMultiMode = _selectedIds.isNotEmpty;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PartCard(
                      part: part,
                      showCheckbox: inMultiMode,
                      checked: isSelected,
                      onTap: () {
                        if (inMultiMode) {
                          setState(() {
                            if (isSelected) {
                              _selectedIds.remove(part.id);
                            } else {
                              _selectedIds.add(part.id!);
                            }
                          });
                        } else {
                          _showPartDetail(context, part);
                        }
                      },
                      onDelete: () => _confirmDelete(context, provider, part),
                      onLongPress: () =>
                          _showContextMenu(context, part, provider),
                    ),
                  );
                }),
          ],
        );
      },
    );
  }

  // ─── 长按菜单 ──────────────────────────────────

  void _showContextMenu(
      BuildContext context, Part part, PartProvider provider) {
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(part.name,
                    style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.checklist_outlined),
                title: const Text('加入多选'),
                onTap: () {
                  setState(() => _selectedIds.add(part.id!));
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('编辑'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showAddEditDialog(context, existingPart: part);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: cs.error),
                title: Text('删除', style: TextStyle(color: cs.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete(context, provider, part);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ─── 配件详情 / 编辑 ──────────────────────────

  void _showPartDetail(BuildContext context, Part part) {
    _showAddEditDialog(context, existingPart: part);
  }

  void _showAddEditDialog(BuildContext context, {Part? existingPart}) {
    final cs = Theme.of(context).colorScheme;
    final isEdit = existingPart != null;

    final catController = TextEditingController(text: existingPart?.category ?? '');
    final nameController = TextEditingController(text: existingPart?.name ?? '');
    final priceController =
        TextEditingController(text: existingPart?.price.toString() ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text(isEdit ? '编辑配件' : '添加配件',
            style: TextStyle(color: cs.onSurface)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: catController,
                decoration: const InputDecoration(
                    labelText: '品类', hintText: 'CPU / 主板 / ...'),
                style: TextStyle(color: cs.onSurface),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                    labelText: '名称', hintText: '配件名称'),
                style: TextStyle(color: cs.onSurface),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: '价格'),
                keyboardType: TextInputType.number,
                style: TextStyle(color: cs.onSurface),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () async {
              final cat = catController.text.trim();
              final name = nameController.text.trim();
              final price = int.tryParse(priceController.text.trim());
              if (cat.isEmpty || name.isEmpty || price == null || price <= 0) {
                return;
              }

              final provider = context.read<PartProvider>();
              if (isEdit) {
                await provider.updatePart(Part(
                  id: existingPart.id,
                  category: cat,
                  name: name,
                  price: price,
                  createdAt: existingPart.createdAt,
                ));
              } else {
                await provider.addPart(Part(
                    category: cat, name: name, price: price));
              }
              Navigator.pop(ctx);
            },
            child: Text(isEdit ? '保存' : '添加'),
          ),
        ],
      ),
    );
  }

  // ─── 删除 ──────────────────────────────────────

  void _confirmDelete(BuildContext context, PartProvider provider, Part part) {
    final cs = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text('删除配件', style: TextStyle(color: cs.onSurface)),
        content: Text('确定删除「${part.name}」吗？',
            style: TextStyle(color: cs.onSurface)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () {
              provider.deletePart(part.id!);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: cs.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _batchDelete(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        title:
            Text('批量删除', style: TextStyle(color: cs.onSurface)),
        content: Text('确定删除选中的 ${_selectedIds.length} 个配件吗？',
            style: TextStyle(color: cs.onSurface)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: cs.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await context.read<PartProvider>().deleteParts(_selectedIds.toList());
      setState(() => _selectedIds.clear());
    }
  }
}
