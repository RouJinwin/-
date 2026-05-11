import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../providers/part_provider.dart';
import '../models/plan.dart';

class PlanDetailScreen extends StatefulWidget {
  final int planId;

  const PlanDetailScreen({super.key, required this.planId});

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  Plan? _plan;
  bool _loading = true;
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final provider = context.read<PartProvider>();
    final plan = await provider.getPlan(widget.planId);
    setState(() {
      _plan = plan;
      _nameController.text = plan?.name ?? '';
      _loading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('方案详情')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_plan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('方案详情')),
        body: const Center(child: Text('方案不存在')),
      );
    }

    final plan = _plan!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('方案详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () => _saveName(context),
            tooltip: '保存名称',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 方案名称
          TextField(
            controller: _nameController,
            style: TextStyle(
                color: cs.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: '方案名称',
              hintStyle: TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.5)),
              border: InputBorder.none,
            ),
          ),

          // 总价
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            child: Text('总价 ¥${plan.totalPrice}',
                style: TextStyle(
                    color: cs.primary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
          ),

          // 实例图片
          _buildImageSection(cs),

          const SizedBox(height: 16),

          // 配件列表
          Text('配件清单',
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),

          ...plan.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.outline, width: 0.5),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: Text(item.category,
                            style: TextStyle(
                                color: cs.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ),
                      Expanded(
                        child: Text(item.partName,
                            style: TextStyle(
                                color: cs.onSurface, fontSize: 14)),
                      ),
                      Text('¥${item.partPrice}',
                          style: TextStyle(
                              color: cs.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              )),

          const SizedBox(height: 24),

          // 编辑名称存储后重新加载
          OutlinedButton.icon(
            onPressed: () => _pickImage(),
            icon: const Icon(Icons.add_a_photo),
            label: const Text('添加实例图片'),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(ColorScheme cs) {
    if (_plan!.imagePath == null) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: cs.onSurface.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: cs.outline.withValues(alpha: 0.5), width: 0.5),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo,
                  size: 32, color: cs.onSurfaceVariant.withValues(alpha: 0.4)),
              const SizedBox(height: 4),
              Text('点击下方按钮添加实例图片',
                  style: TextStyle(
                      color: cs.onSurfaceVariant.withValues(alpha: 0.4),
                      fontSize: 12)),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Image.file(
            File(_plan!.imagePath!),
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              onPressed: () {
                setState(() => _plan = _plan!.copyWith(imagePath: null));
                _saveImage(null);
              },
              icon: const Icon(Icons.close, color: Colors.white, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: false,
    );

    if (result == null || result.files.isEmpty) return;

    final srcPath = result.files.single.path;
    if (srcPath == null) return;

    // 复制到应用目录
    final dir = await getApplicationDocumentsDirectory();
    final imgDir = Directory('${dir.path}/plan_images');
    if (!await imgDir.exists()) await imgDir.create(recursive: true);

    final destPath =
        '${imgDir.path}/plan_${widget.planId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(srcPath).copy(destPath);

    setState(() => _plan = _plan!.copyWith(imagePath: destPath));
    _saveImage(destPath);
  }

  Future<void> _saveImage(String? path) async {
    final provider = context.read<PartProvider>();
    final updated = _plan!.copyWith(imagePath: path);
    await provider.updatePlan(updated);
  }

  Future<void> _saveName(BuildContext context) async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    final provider = context.read<PartProvider>();
    final updated = _plan!.copyWith(name: newName);
    await provider.updatePlan(updated);
    setState(() => _plan = updated);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('方案名称已保存')),
      );
    }
  }
}
