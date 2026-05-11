import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/theme_state.dart';
import '../providers/part_provider.dart';
import '../models/part.dart';
import '../widgets/build_slot.dart';
import '../widgets/price_bar.dart';
import '../widgets/part_card.dart';

class BuilderScreen extends StatelessWidget {
  BuilderScreen({super.key}) {
    _imageKey = GlobalKey();
  }

  late final GlobalKey _imageKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('装机助手'),
        actions: [
          _themeToggle(context),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => _confirmClear(context),
            tooltip: '清空配置',
          ),
        ],
      ),
      body: Consumer<PartProvider>(
        builder: (context, provider, _) {
          final cs = Theme.of(context).colorScheme;

          if (provider.allParts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.build_circle_outlined,
                      size: 64, color: cs.onSurface.withValues(alpha: 0.1)),
                  const SizedBox(height: 16),
                  Text('配件库还没有数据',
                      style:
                          TextStyle(fontSize: 18, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Text('请先在"导入"页面添加配件',
                      style: TextStyle(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.6))),
                ],
              ),
            );
          }

          final build = provider.build;
          final totalPrice = provider.totalPrice;
          final selectedCount = build.values.whereType<Part>().length;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: PartProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = PartProvider.categories[index];
                    final selected = build[category];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BuildSlot(
                        category: category,
                        partName: selected?.name,
                        partPrice: selected?.price,
                        onSelect: () =>
                            _showPartPicker(context, category, provider),
                        onRemove: selected != null
                            ? () => provider.removePart(category)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              PriceBar(
                totalPrice: totalPrice,
                selectedCount: selectedCount,
                onExport: () => _showExportDialog(context, provider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _themeToggle(BuildContext context) {
    final ts = ThemeState.of(context);
    final isDark = ts?.themeMode == ThemeMode.dark;
    return IconButton(
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: ts?.toggleTheme,
      tooltip: isDark ? '切换浅色' : '切换深色',
    );
  }

  // ─── 导出对话框 ─────────────────────────────

  void _showExportDialog(BuildContext context, PartProvider provider) {
    final cs = Theme.of(context).colorScheme;
    final selected =
        provider.build.entries.where((e) => e.value != null).toList();

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择配件')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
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
                const SizedBox(height: 20),
                Text('保存配置方案',
                    style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _OptionTile(
                        icon: Icons.description_outlined,
                        title: '纯文本',
                        subtitle: '保存为 .txt 文件',
                        onTap: () {
                          Navigator.pop(ctx);
                          _saveAsText(context, provider, selected);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OptionTile(
                        icon: Icons.image_outlined,
                        title: '图片',
                        subtitle: '精美排版卡片',
                        onTap: () {
                          Navigator.pop(ctx);
                          _saveAsImage(context, provider, selected);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: _OptionTile(
                    icon: Icons.folder_copy_outlined,
                    title: '保存到方案',
                    subtitle: '存入方案 Tab 方便随时查看修改',
                    onTap: () {
                      Navigator.pop(ctx);
                      _saveToPlans(context, provider);
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── 文本保存 ───────────────────────────────

  Future<void> _saveAsText(BuildContext context, PartProvider provider,
      List<MapEntry<String, Part?>> selected) async {
    final buffer = StringBuffer();
    buffer.writeln('装机配置方案');
    buffer.writeln('━' * 20);
    buffer.writeln('');
    for (final entry in selected) {
      buffer.writeln('${entry.key}：${entry.value!.name}       ${entry.value!.price}');
    }
    buffer.writeln('');
    buffer.writeln('━' * 20);
    buffer.writeln('总价：¥${provider.totalPrice}');
    buffer.writeln('日期：${DateTime.now().toString().split('.')[0]}');

    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          '${dir.path}/config_${DateTime.now().millisecondsSinceEpoch}.txt';
      await File(filePath).writeAsString(buffer.toString());

      if (context.mounted) {
        await Share.shareXFiles([XFile(filePath)],
            subject: '装机配置方案');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  // ─── 图片保存 ───────────────────────────────

  Future<void> _saveAsImage(BuildContext context, PartProvider provider,
      List<MapEntry<String, Part?>> selected) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 用 Overlay 渲染配置卡片并截图
    final entry = OverlayEntry(
      builder: (ctx) => Positioned(
        left: -2000,
        top: 0,
        child: SizedBox(
          width: 400,
          child: RepaintBoundary(
            key: _imageKey,
            child: _ConfigCard(
              selected: selected,
              totalPrice: provider.totalPrice,
              isDark: isDark,
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(entry);

    // 等待渲染完成
    await Future.delayed(const Duration(milliseconds: 200));

    try {
      final boundary =
          _imageKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        entry.remove();
        return;
      }

      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        entry.remove();
        return;
      }

      final pngBytes = byteData.buffer.asUint8List();
      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          '${dir.path}/config_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(filePath).writeAsBytes(pngBytes);

      entry.remove();

      if (context.mounted) {
        await Share.shareXFiles([XFile(filePath)],
            subject: '装机配置方案');
      }
    } catch (e) {
      entry.remove();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('图片生成失败: $e')),
        );
      }
    }
  }

  // ─── 保存到方案 ─────────────────────────────

  void _saveToPlans(BuildContext context, PartProvider provider) {
    final cs = Theme.of(context).colorScheme;
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text('保存到方案', style: TextStyle(color: cs.onSurface)),
        content: TextField(
          controller: nameController,
          autofocus: true,
          style: TextStyle(color: cs.onSurface),
          decoration: const InputDecoration(
            hintText: '方案名称（例如：游戏主力机 - RTX 4070）',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              final ok = await provider.saveBuildAsPlan(name);
              Navigator.pop(ctx);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('方案已保存')),
                );
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  // ─── 配件选择 ───────────────────────────────

  void _showPartPicker(
      BuildContext context, String category, PartProvider provider) {
    final allParts = provider.partsOfCategory(category);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return _PartPickerSheet(
          category: category,
          allParts: allParts,
          provider: provider,
        );
      },
    );
  }

  void _confirmClear(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.read<PartProvider>();
    if (provider.build.values.whereType<Part>().isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text('清空配置', style: TextStyle(color: cs.onSurface)),
        content: Text('确定清空当前装机配置吗？',
            style: TextStyle(color: cs.onSurface)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              provider.clearBuild();
              Navigator.pop(ctx);
            },
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }
}

// ─── 导出选项 Tile ────────────────────────────

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: cs.onSurface.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline, width: 0.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: cs.primary),
            const SizedBox(height: 10),
            Text(title,
                style: TextStyle(
                    color: cs.onSurface, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(
                    color: cs.onSurfaceVariant, fontSize: 12),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─── 图片配置卡片 ─────────────────────────────

class _ConfigCard extends StatelessWidget {
  final List<MapEntry<String, Part?>> selected;
  final int totalPrice;
  final bool isDark;

  const _ConfigCard({
    required this.selected,
    required this.totalPrice,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF1A1D23) : Colors.white;
    final textColor = isDark ? const Color(0xFFE8EAED) : const Color(0xFF1F1F1F);
    final secondary = isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368);
    final accent = isDark ? const Color(0xFF8AB4F8) : const Color(0xFF1565C0);
    final cardBg = isDark ? const Color(0xFF252830) : const Color(0xFFF1F3F4);
    final border = isDark ? const Color(0xFF3C4043) : const Color(0xFFDADCE0);

    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(24),
      color: bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题栏
          Row(
            children: [
              Icon(Icons.build_circle, color: accent, size: 24),
              const SizedBox(width: 8),
              Text('装机配置方案',
                  style: TextStyle(
                      color: textColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Text(dateStr, style: TextStyle(color: secondary, fontSize: 13)),
          const SizedBox(height: 20),

          // 配件列表
          ...selected.map((entry) {
            final cat = entry.key;
            final part = entry.value!;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: border, width: 0.5),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(cat,
                        style: TextStyle(
                            color: accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                  Expanded(
                    child: Text(part.name,
                        style: TextStyle(color: textColor, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  Text('¥${part.price}',
                      style: TextStyle(
                          color: accent,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          // 分隔线
          Container(height: 1, color: border),
          const SizedBox(height: 16),

          // 总价
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('总价',
                  style: TextStyle(
                      color: secondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500)),
              Text('¥$totalPrice',
                  style: TextStyle(
                      color: accent,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),

          // 底部水印
          Center(
            child: Text('装机助手 App 生成 · $dateStr',
                style: TextStyle(color: secondary, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

// ─── 配件选择 BottomSheet ────────────────────

class _PartPickerSheet extends StatefulWidget {
  final String category;
  final List<Part> allParts;
  final PartProvider provider;

  const _PartPickerSheet({
    required this.category,
    required this.allParts,
    required this.provider,
  });

  @override
  State<_PartPickerSheet> createState() => _PartPickerSheetState();
}

class _PartPickerSheetState extends State<_PartPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  List<Part> get _filtered {
    if (_query.isEmpty) return widget.allParts;
    final q = _query.toLowerCase();
    return widget.allParts.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.price.toString().contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = _filtered;
    final isSearching = _query.isNotEmpty;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (ctx, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Text('选择 ${widget.category}',
                      style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w500)),
                  const Spacer(),
                  Text(
                      isSearching
                          ? '${filtered.length}/${widget.allParts.length}'
                          : '${widget.allParts.length} 个',
                      style: TextStyle(
                          color: cs.onSurfaceVariant, fontSize: 13)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(color: cs.onSurface, fontSize: 14),
                cursorColor: cs.primary,
                decoration: InputDecoration(
                  hintText: '搜索配件（名称 / 价格）...',
                  hintStyle: TextStyle(
                      color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                      fontSize: 13),
                  prefixIcon: Icon(Icons.search,
                      size: 18, color: cs.onSurfaceVariant),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: Icon(Icons.clear,
                              size: 16, color: cs.onSurfaceVariant),
                          visualDensity: VisualDensity.compact,
                        )
                      : null,
                  filled: true,
                  fillColor: cs.onSurface.withValues(alpha: 0.04),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 9),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                          isSearching ? '没有匹配的配件' : '该品类暂无配件',
                          style: TextStyle(color: cs.onSurfaceVariant)))
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final part = filtered[index];
                        final isSelected =
                            widget.provider.build[widget.category]?.id ==
                                part.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: PartCard(
                            part: part,
                            onTap: () {
                              widget.provider
                                  .selectPart(widget.category, part);
                              Navigator.pop(ctx);
                            },
                          )._selected(isSelected, cs.primary),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

extension _PartCardExtension on Widget {
  Widget _selected(bool isSelected, Color primary) {
    if (!isSelected) return this;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary, width: 1.5),
      ),
      child: this,
    );
  }
}
