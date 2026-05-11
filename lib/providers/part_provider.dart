import 'dart:async';
import 'package:flutter/material.dart';
import '../models/part.dart';
import '../models/plan.dart';
import '../database/database_helper.dart';
import '../services/txt_parser.dart';

class PartProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Part> _allParts = [];
  final Map<String, Part?> _build = {};
  String _searchQuery = '';
  String? _filterCategory;
  Timer? _debounce;
  bool _sortByPrice = false;

  List<Plan> _plans = [];

  // ─── Categories ───────────────────────────────────

  static const categories = [
    'CPU', '主板', '散热', '内存', '硬盘',
    '显卡', '电源', '机箱', '风扇', '显示器', '配件',
  ];

  // ─── Parts Getters ───────────────────────────────

  List<Part> get allParts => _allParts;
  Map<String, Part?> get build => Map.unmodifiable(_build);
  bool get sortByPrice => _sortByPrice;

  int get totalPrice =>
      _build.values.whereType<Part>().fold(0, (sum, p) => sum + p.price);

  String get searchQuery => _searchQuery;
  String? get filterCategory => _filterCategory;

  List<Part> get filteredParts {
    var result = _allParts;

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((p) {
        return p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q);
      }).toList();
    }

    if (_filterCategory != null) {
      result = result.where((p) => p.category == _filterCategory).toList();
    }

    if (_sortByPrice) {
      result = List.from(result)..sort((a, b) => a.price.compareTo(b.price));
    }

    return result;
  }

  Map<String, List<Part>> get groupedParts {
    final map = <String, List<Part>>{};
    for (final cat in categories) {
      var list = filteredParts.where((p) => p.category == cat).toList();
      if (_sortByPrice) list.sort((a, b) => a.price.compareTo(b.price));
      if (list.isNotEmpty) map[cat] = list;
    }
    return map;
  }

  List<Part> partsOfCategory(String category) {
    var list = _allParts.where((p) => p.category == category).toList();
    if (_sortByPrice) list.sort((a, b) => a.price.compareTo(b.price));
    return list;
  }

  // ─── Plans Getters ───────────────────────────────

  List<Plan> get plans => _plans;

  // ─── Data Load ───────────────────────────────────

  Future<void> loadAll() async {
    _allParts = await _db.getAllParts();
    _plans = await _db.getAllPlans();
    notifyListeners();
  }

  Future<void> loadParts() async {
    _allParts = await _db.getAllParts();
    notifyListeners();
  }

  Future<void> loadPlans() async {
    _plans = await _db.getAllPlans();
    notifyListeners();
  }

  // ─── Sort ────────────────────────────────────────

  void toggleSort() {
    _sortByPrice = !_sortByPrice;
    notifyListeners();
  }

  // ─── Import ──────────────────────────────────────

  Future<Map<String, dynamic>> importFromText(String content) async {
    final result = TxtParser.parse(content);
    final inserted = await _db.insertParts(result.parts);
    final dbDup = result.parts.length - inserted;
    await loadParts();
    return {
      'inserted': inserted,
      'errors': result.errorCount,
      'skipped_no_price': result.skippedCount,
      'skipped_dup': dbDup,
      'errorSamples': result.errorSamples,
    };
  }

  // ─── Part CRUD ───────────────────────────────────

  Future<bool> addPart(Part part) async {
    final id = await _db.insertPart(part);
    if (id > 0) {
      await loadParts();
      return true;
    }
    return false;
  }

  Future<bool> updatePart(Part part) async {
    final ok = await _db.updatePart(part);
    if (ok) await loadParts();
    return ok;
  }

  Future<bool> deletePart(int id) async {
    final ok = await _db.deletePart(id);
    if (ok) await loadParts();
    return ok;
  }

  Future<int> deleteParts(List<int> ids) async {
    final count = await _db.deleteParts(ids);
    if (count > 0) await loadParts();
    return count;
  }

  // ─── Build Ops ───────────────────────────────────

  void selectPart(String category, Part part) {
    _build[category] = part;
    notifyListeners();
  }

  void removePart(String category) {
    _build[category] = null;
    notifyListeners();
  }

  void clearBuild() {
    _build.clear();
    notifyListeners();
  }

  // ─── Search ──────────────────────────────────────

  void setSearchQuery(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = query;
      notifyListeners();
    });
  }

  void setFilterCategory(String? category) {
    _filterCategory = category;
    notifyListeners();
  }

  // ─── Export ──────────────────────────────────────

  Future<String> exportToText() async => await _db.exportToText();

  // ─── Plans CRUD ──────────────────────────────────

  /// 从装机配置保存方案
  Future<int> insertPlan(Plan plan) async {
    final id = await _db.insertPlan(plan);
    await loadPlans();
    return id;
  }

  Future<bool> saveBuildAsPlan(String name) async {
    final items = <PlanItem>[];
    for (final entry in _build.entries) {
      if (entry.value != null) {
        items.add(PlanItem(
          planId: 0,
          category: entry.key,
          partName: entry.value!.name,
          partPrice: entry.value!.price,
        ));
      }
    }
    if (items.isEmpty) return false;

    final plan = Plan(name: name, items: items);
    await _db.insertPlan(plan);
    await loadPlans();
    return true;
  }

  Future<bool> updatePlan(Plan plan) async {
    await _db.updatePlan(plan);
    await loadPlans();
    return true;
  }

  Future<bool> deletePlan(int id) async {
    final ok = await _db.deletePlan(id);
    if (ok) await loadPlans();
    return ok;
  }

  Future<Plan?> getPlan(int id) async {
    return await _db.getPlan(id);
  }

  // ─── Cleanup ─────────────────────────────────────

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
