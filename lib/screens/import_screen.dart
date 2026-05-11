import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:enough_convert/enough_convert.dart';
import '../services/theme_state.dart';
import '../providers/part_provider.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  String? _lastFilePath;
  bool _loading = false;
  Map<String, dynamic>? _result;

  String _decodeBytes(List<int> bytes) {
    final data = bytes.length >= 3 &&
            bytes[0] == 0xEF &&
            bytes[1] == 0xBB &&
            bytes[2] == 0xBF
        ? bytes.sublist(3)
        : bytes;

    final utf8Result = utf8.decode(data, allowMalformed: true);
    if (!utf8Result.contains('�')) return utf8Result;

    try {
      return gbk.decode(data);
    } catch (_) {}

    return utf8Result;
  }

  Future<void> _pickAndImport() async {
    setState(() => _loading = true);

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        setState(() => _loading = false);
        return;
      }

      final file = result.files.single;
      if (file.bytes == null) {
        setState(() => _loading = false);
        return;
      }

      _lastFilePath = file.name;
      final content = _decodeBytes(file.bytes!);
      final provider = context.read<PartProvider>();
      final importResult = await provider.importFromText(content);

      if (!mounted) return;
      setState(() {
        _result = importResult;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导入失败: $e')),
        );
      }
    }
  }

  Future<void> _pasteAndImport() async {
    final cs = Theme.of(context).colorScheme;
    final controller = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('粘贴导入'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            maxLines: 10,
            style: TextStyle(color: cs.onSurface, fontSize: 13),
            decoration: InputDecoration(
              hintText: '粘贴配件数据...\n格式：品类：名称 价格',
              hintStyle: TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.5)),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('导入')),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    final content = controller.text.trim();
    if (content.isEmpty) return;

    setState(() => _loading = true);
    final provider = context.read<PartProvider>();
    final importResult = await provider.importFromText(content);

    if (!mounted) return;
    setState(() {
      _result = importResult;
      _loading = false;
      _lastFilePath = '粘贴导入';
    });
  }

  Future<void> _exportParts() async {
    try {
      final provider = context.read<PartProvider>();
      final content = await provider.exportToText();

      if (content.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('配件库为空，没有数据可导出')),
          );
        }
        return;
      }

      // 保存到本地，再分享
      final dir = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${dir.path}/backup');
      if (!await backupDir.exists()) await backupDir.create(recursive: true);
      final timestamp = DateTime.now()
          .toString()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final filePath = '${backupDir.path}/parts_backup_$timestamp.txt';
      await File(filePath).writeAsString(content);
      if (mounted) {
        await Share.shareXFiles([XFile(filePath)],
            subject: '配件库备份');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<PartProvider>();
    final hasParts = provider.allParts.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('导入'),
        actions: [
          _themeToggle(context),
          if (hasParts)
            IconButton(
              icon: const Icon(Icons.file_download_outlined),
              onPressed: _exportParts,
              tooltip: '导出配件库',
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _infoCard(cs),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: _loading ? null : _pickAndImport,
              icon: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                          CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.upload_file),
              label: Text(_loading ? '导入中...' : '选择 TXT 文件'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _loading ? null : _pasteAndImport,
              icon: const Icon(Icons.paste_outlined),
              label: const Text('粘贴导入'),
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 24),
            _resultCard(cs),
            if ((_result!['errorSamples'] as List<String>?)?.isNotEmpty ==
                true) ...[
              const SizedBox(height: 16),
              _errorSamplesCard(cs),
            ],
          ],
          if (hasParts) ...[
            const SizedBox(height: 32),
            _exportCard(cs),
          ],
          if (_lastFilePath != null) ...[
            const SizedBox(height: 16),
            Text('最近导入：$_lastFilePath',
                style: TextStyle(
                    color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                    fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _infoCard(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline, width: 0.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.info_outline, color: cs.primary),
            const SizedBox(width: 8),
            Text('TXT 格式说明',
                style: TextStyle(
                    color: cs.onSurface, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          Text('每行一个配件：品类：名称 价格',
              style: TextStyle(color: cs.onSurface)),
          const SizedBox(height: 4),
          Text('CPU：AMD R5 5600（散片） 680',
              style: TextStyle(color: cs.onSurfaceVariant)),
          const SizedBox(height: 8),
          Text(
            '品类后跟中文冒号。价格须为正整数。',
            style: TextStyle(
                color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(ColorScheme cs) {
    final r = _result!;
    return Container(
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: cs.primary.withValues(alpha: 0.3), width: 0.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _row(Icons.check_circle, '成功导入', '${r['inserted']} 条', cs.primary),
          if (((r['skipped_no_price'] as int?) ?? 0) > 0)
            _row(Icons.info_outline, '无价格跳过', '${r['skipped_no_price']} 条',
                cs.onSurfaceVariant),
          if (((r['skipped_dup'] as int?) ?? 0) > 0)
            _row(Icons.skip_next, '重复跳过', '${r['skipped_dup']} 条',
                const Color(0xFFFFB74D)),
          if (((r['errors'] as int?) ?? 0) > 0)
            _row(Icons.error, '格式错误', '${r['errors']} 条', cs.error),
        ].withSpacing(6),
      ),
    );
  }

  Widget _errorSamplesCard(ColorScheme cs) {
    final samples = (_result!['errorSamples'] as List<String>?) ?? [];
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: cs.error.withValues(alpha: 0.3), width: 0.5),
      ),
      padding: const EdgeInsets.all(12),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: Row(
          children: [
            Icon(Icons.error_outline, color: cs.error, size: 20),
            const SizedBox(width: 8),
            Text('错误行示例（${samples.length} 条）',
                style: TextStyle(color: cs.error, fontSize: 14)),
          ],
        ),
        children: samples
            .map((s) => Padding(
                  padding:
                      const EdgeInsets.only(bottom: 6, left: 28),
                  child: Text('• $s',
                      style: TextStyle(
                          color: cs.onSurfaceVariant, fontSize: 12)),
                ))
            .toList(),
      ),
    );
  }

  Widget _exportCard(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline, width: 0.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.backup_outlined, color: cs.primary),
            const SizedBox(width: 8),
            Text('数据备份',
                style: TextStyle(
                    color: cs.onSurface, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          Text('导出配件库为 TXT 文件。可选择保存位置。',
              style: TextStyle(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                  fontSize: 13)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _exportParts,
            icon: const Icon(Icons.file_download_outlined),
            label: const Text('导出配件库'),
          ),
        ],
      ),
    );
  }

  // ─── 主题 ─────────────────────────────────────

  Widget _themeToggle(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.palette_outlined),
      onPressed: () => _showThemePanel(context),
      tooltip: '主题设置',
    );
  }

  void _showThemePanel(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _ThemePanel(cs: cs),
    );
  }

  Widget _row(IconData icon, String label, String count, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(label,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface)),
        const Spacer(),
        Text(count,
            style:
                TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ─── 主题设置面板 ────────────────────────────

class _ThemePanel extends StatefulWidget {
  final ColorScheme cs;

  const _ThemePanel({required this.cs});

  @override
  State<_ThemePanel> createState() => _ThemePanelState();
}

class _ThemePanelState extends State<_ThemePanel> {
  final _hexController = TextEditingController();
  bool _hexFocused = false;

  static const _morandiColors = [
    Color(0xFF1E90FF), // 默认蓝
    Color(0xFFA3B5A6), // 鼠尾草绿
    Color(0xFFC4A9A0), // 灰粉
    Color(0xFFC4846A), // 陶土橙
    Color(0xFFB8B0A4), // 暖灰
    Color(0xFFB0A4B8), // 淡紫
    Color(0xFFD4B5B5), // 灰玫红
    Color(0xFF9B8EC4), // 薰衣草紫
  ];

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _applyHex() {
    var hex = _hexController.text.trim();
    if (hex.startsWith('#')) hex = hex.substring(1);
    if (hex.isEmpty) return;
    if (hex.length == 6) hex = 'FF$hex';
    final v = int.tryParse(hex, radix: 16);
    if (v != null && mounted) {
      ThemeState.read(context)?.onColorChanged(Color(v));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = widget.cs;
    final ts = ThemeState.of(context);
    final currentColor = ts?.seedColor ?? const Color(0xFF1E90FF);
    final isDark = ts?.themeMode == ThemeMode.dark;

    // 只在HEX输入框未聚焦时同步显示当前颜色
    if (!_hexFocused) {
      final hex =
          currentColor.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase();
      if (_hexController.text != hex) {
        _hexController.text = hex;
      }
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: cs.outline, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            Text('主题设置',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),

            // 深色/浅色
            Row(
              children: [
                Icon(Icons.light_mode, color: cs.onSurfaceVariant, size: 20),
                const SizedBox(width: 8),
                Text('深色模式', style: TextStyle(color: cs.onSurface)),
                const Spacer(),
                Switch(
                  value: isDark,
                  onChanged: (_) => ThemeState.read(context)?.toggleTheme(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 莫兰迪预设
            Text('配色预设',
                style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12, runSpacing: 10,
              children: _morandiColors.map((c) {
                final selected = c.value == currentColor.value;
                return GestureDetector(
                  onTap: () => ThemeState.read(context)?.onColorChanged(c),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: c, shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: cs.onSurface, width: 2.5)
                          : Border.all(color: cs.outlineVariant, width: 0.5),
                      boxShadow: selected
                          ? [BoxShadow(color: c.withValues(alpha: 0.4), blurRadius: 8)]
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // HEX 输入
            Row(
              children: [
                Text('#', style: TextStyle(color: cs.onSurface, fontSize: 16)),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: _hexController,
                    style: TextStyle(color: cs.onSurface, fontSize: 14),
                    keyboardType: TextInputType.text,
                    onChanged: (_) => _hexFocused = true,
                    onTap: () => _hexFocused = true,
                    onSubmitted: (_) {
                      _applyHex();
                      _hexFocused = false;
                    },
                    decoration: InputDecoration(
                      hintText: '1E90FF',
                      hintStyle: TextStyle(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                          fontSize: 13),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    _applyHex();
                    _hexFocused = false;
                  },
                  child: const Text('应用'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ThemeState.read(context)?.onColorChanged(null),
                child: const Text('恢复默认'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

extension _Spacing on List<Widget> {
  List<Widget> withSpacing(double spacing) {
    final result = <Widget>[];
    for (int i = 0; i < length; i++) {
      if (i > 0) result.add(SizedBox(height: spacing));
      result.add(this[i]);
    }
    return result;
  }
}
