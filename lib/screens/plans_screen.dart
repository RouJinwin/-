import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/part_provider.dart';
import '../models/plan.dart';
import 'plan_detail_screen.dart';

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final _budgetController = TextEditingController();
  int? _budget;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  List<Plan> _sortedPlans(List<Plan> plans) {
    if (_budget == null) return plans;
    final sorted = List<Plan>.from(plans)
      ..sort((a, b) =>
          (a.totalPrice - _budget!).abs().compareTo(
              (b.totalPrice - _budget!).abs()));
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('方案')),
      body: Consumer<PartProvider>(
        builder: (context, provider, _) {
          final plans = provider.plans;
          final sorted = _sortedPlans(plans);

          // 空状态
          if (plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open,
                      size: 64, color: cs.onSurface.withValues(alpha: 0.1)),
                  const SizedBox(height: 16),
                  Text('还没有保存的方案',
                      style: TextStyle(
                          fontSize: 18, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Text('在"装机"页面完成搭配后点击导出即可保存方案',
                      style: TextStyle(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                          fontSize: 13)),
                ],
              ),
            );
          }

          return Column(
            children: [
              // 预算搜索栏
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: _budgetController,
                  keyboardType: TextInputType.number,
                  onChanged: (v) {
                    setState(() {
                      _budget = int.tryParse(v.trim());
                    });
                  },
                  style: TextStyle(color: cs.onSurface, fontSize: 14),
                  cursorColor: cs.primary,
                  decoration: InputDecoration(
                    hintText: '输入预算金额，匹配相近方案...',
                    hintStyle: TextStyle(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                        fontSize: 13),
                    prefixIcon: Icon(Icons.search,
                        size: 18, color: cs.onSurfaceVariant),
                    suffixIcon: _budget != null
                        ? IconButton(
                            onPressed: () {
                              _budgetController.clear();
                              setState(() => _budget = null);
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
              if (_budget != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Text(
                    '按预算 ¥$_budget 相近排序 · ${sorted.length} 个方案',
                    style: TextStyle(
                        color: cs.primary, fontSize: 11),
                  ),
                ),
              const SizedBox(height: 4),
              Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final plan = sorted[index];
                    return _PlanCard(
                      plan: plan,
                      budget: _budget,
                      onTap: () => _openDetail(context, plan),
                      onDelete: () =>
                          _confirmDelete(context, provider, plan),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, Plan plan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlanDetailScreen(planId: plan.id!),
      ),
    );
  }

  void _confirmDelete(BuildContext context, PartProvider provider, Plan plan) {
    final cs = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text('删除方案', style: TextStyle(color: cs.onSurface)),
        content: Text('确定删除「${plan.name}」吗？',
            style: TextStyle(color: cs.onSurface)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () {
              provider.deletePlan(plan.id!);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: cs.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}

// ─── 方案卡片 ────────────────────────────────────

class _PlanCard extends StatelessWidget {
  final Plan plan;
  final int? budget;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PlanCard({
    required this.plan,
    required this.budget,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    const coreCategories = ['CPU', '显卡', '内存', '硬盘', '电源', '散热'];
    final coreItems = <PlanItem>[];
    for (final cat in coreCategories) {
      final item = plan.items.where((i) => i.category == cat).firstOrNull;
      if (item != null) coreItems.add(item);
    }

    // 预算差值
    final diff = budget != null ? plan.totalPrice - budget! : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: diff != null
                  ? cs.primary.withValues(alpha: diff.abs() <= 200 ? 0.6 : 0.15)
                  : cs.outline,
              width: 0.5,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(plan.name,
                        style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                  ),
                  if (diff != null) ...[
                    Text(
                      diff == 0
                          ? '正好'
                          : diff > 0
                              ? '+¥$diff'
                              : '-¥${-diff}',
                      style: TextStyle(
                        color: diff.abs() <= 200
                            ? cs.primary
                            : cs.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text('¥${plan.totalPrice}',
                      style: TextStyle(
                          color: cs.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.close, size: 18),
                    color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...coreItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          child: Text(item.category,
                              style: TextStyle(
                                  color: cs.onSurfaceVariant
                                      .withValues(alpha: 0.7),
                                  fontSize: 12)),
                        ),
                        Expanded(
                          child: Text(item.partName,
                              style: TextStyle(
                                  color: cs.onSurface, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        Text('¥${item.partPrice}',
                            style: TextStyle(
                                color: cs.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  )),
              if (plan.imagePath != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(plan.imagePath!),
                    height: 80,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
