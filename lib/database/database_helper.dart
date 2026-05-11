import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/part.dart';
import '../models/plan.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'diypc_parts.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS plans (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              image_path TEXT,
              created_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS plan_items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              plan_id INTEGER NOT NULL,
              category TEXT NOT NULL,
              part_name TEXT NOT NULL,
              part_price INTEGER NOT NULL,
              FOREIGN KEY (plan_id) REFERENCES plans(id) ON DELETE CASCADE
            )
          ''');
        }
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE parts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE UNIQUE INDEX idx_category_name ON parts (category, name)
    ''');
    await db.execute('''
      CREATE TABLE plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        image_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        category TEXT NOT NULL,
        part_name TEXT NOT NULL,
        part_price INTEGER NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES plans(id) ON DELETE CASCADE
      )
    ''');
  }

  // ─── Parts CRUD ──────────────────────────────────

  Future<List<Part>> getAllParts() async {
    final db = await database;
    final result = await db.query('parts', orderBy: 'category, name');
    return result.map((map) => Part.fromMap(map)).toList();
  }

  Future<int> insertParts(List<Part> parts) async {
    final db = await database;
    int inserted = 0;
    for (final part in parts) {
      try {
        final id = await db.insert('parts', part.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
        if (id > 0) inserted++;
      } catch (_) {}
    }
    return inserted;
  }

  Future<int> insertPart(Part part) async {
    final db = await database;
    return await db.insert('parts', part.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<bool> updatePart(Part part) async {
    final db = await database;
    final count = await db.update('parts', part.toMap(),
        where: 'id = ?', whereArgs: [part.id]);
    return count > 0;
  }

  Future<bool> deletePart(int id) async {
    final db = await database;
    final count = await db.delete('parts', where: 'id = ?', whereArgs: [id]);
    return count > 0;
  }

  Future<int> deleteParts(List<int> ids) async {
    final db = await database;
    int deleted = 0;
    for (final id in ids) {
      final c = await db.delete('parts', where: 'id = ?', whereArgs: [id]);
      deleted += c;
    }
    return deleted;
  }

  Future<int> deleteAllParts() async {
    final db = await database;
    return await db.delete('parts');
  }

  Future<String> exportToText() async {
    final parts = await getAllParts();
    final buffer = StringBuffer();
    for (final part in parts) {
      buffer.writeln('${part.category}：${part.name} ${part.price}');
    }
    return buffer.toString();
  }

  // ─── Plans CRUD ──────────────────────────────────

  Future<List<Plan>> getAllPlans() async {
    final db = await database;
    final plansResult = await db.query('plans', orderBy: 'created_at DESC');
    final plans = <Plan>[];

    for (final planMap in plansResult) {
      final planId = planMap['id'] as int;
      final itemsResult = await db.query('plan_items',
          where: 'plan_id = ?', whereArgs: [planId]);
      final items = itemsResult.map((m) => PlanItem.fromMap(m)).toList();
      plans.add(Plan.fromMap(planMap, items: items));
    }

    return plans;
  }

  Future<Plan?> getPlan(int id) async {
    final db = await database;
    final plansResult =
        await db.query('plans', where: 'id = ?', whereArgs: [id]);
    if (plansResult.isEmpty) return null;

    final itemsResult =
        await db.query('plan_items', where: 'plan_id = ?', whereArgs: [id]);
    final items = itemsResult.map((m) => PlanItem.fromMap(m)).toList();
    return Plan.fromMap(plansResult.first, items: items);
  }

  Future<int> insertPlan(Plan plan) async {
    final db = await database;
    final planId = await db.insert('plans', plan.toMap());

    for (final item in plan.items) {
      await db.insert('plan_items', {
        'plan_id': planId,
        'category': item.category,
        'part_name': item.partName,
        'part_price': item.partPrice,
      });
    }

    return planId;
  }

  Future<bool> updatePlan(Plan plan) async {
    final db = await database;
    await db.update('plans', plan.toMap(),
        where: 'id = ?', whereArgs: [plan.id]);

    // 重新写入配件项
    await db.delete('plan_items', where: 'plan_id = ?', whereArgs: [plan.id]);
    for (final item in plan.items) {
      await db.insert('plan_items', {
        'plan_id': plan.id,
        'category': item.category,
        'part_name': item.partName,
        'part_price': item.partPrice,
      });
    }

    return true;
  }

  Future<bool> deletePlan(int id) async {
    final db = await database;
    await db.delete('plan_items', where: 'plan_id = ?', whereArgs: [id]);
    final count = await db.delete('plans', where: 'id = ?', whereArgs: [id]);
    return count > 0;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
