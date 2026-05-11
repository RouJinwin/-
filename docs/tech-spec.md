# 技术规范

## 技术栈

| 层 | 技术 | 版本 |
|---|------|------|
| 框架 | Flutter (Dart) | 3.22+ |
| 数据库 | sqflite (SQLite) | ^2.3.0 |
| 状态管理 | Provider | ^6.1.0 |
| 文件选择 | file_picker | ^6.1.0 |
| 路径工具 | path_provider | ^2.1.0 |
| 路径拼接 | path | ^1.8.0 |

## 项目结构

```
diypc/
├── docs/                           # 项目规范文档
├── devlog/                         # 开发日志
├── CLAUDE.md                       # AI工作指引
├── pubspec.yaml                    # 依赖配置
├── lib/
│   ├── main.dart                   # 入口
│   ├── app.dart                    # MaterialApp + 导航壳
│   ├── models/
│   │   └── part.dart               # 配件数据模型
│   ├── database/
│   │   └── database_helper.dart    # SQLite 操作
│   ├── providers/
│   │   └── part_provider.dart      # 全局状态管理
│   ├── services/
│   │   └── txt_parser.dart         # TXT解析
│   ├── screens/
│   │   ├── builder_screen.dart     # 装机页
│   │   ├── library_screen.dart     # 配件库页
│   │   └── import_screen.dart      # 导入页
│   └── widgets/
│       ├── build_slot.dart         # 装机选择槽
│       ├── part_card.dart          # 配件卡片
│       ├── category_chips.dart     # 品类筛选条
│       ├── search_bar_widget.dart  # 搜索栏
│       └── price_bar.dart          # 总价栏
└── test/
    └── txt_parser_test.dart        # 解析器单元测试
```

## 数据模型

```dart
class Part {
  final int? id;
  final String category;
  final String name;
  final int price;
  final DateTime createdAt;
}
```

### 数据库表结构

```sql
CREATE TABLE parts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category TEXT NOT NULL,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  created_at TEXT NOT NULL
);

CREATE UNIQUE INDEX idx_category_name ON parts (category, name);
```

查重通过数据库 `UNIQUE INDEX + INSERT OR IGNORE` 实现。

## TXT 解析规则

1. 按换行符分割
2. 每行用 `\s+` 正则分割为 tokens
3. tokens[0] = 品类, tokens[last] = 价格, tokens[1..last-1].join(' ') = 名称
4. 校验：品类在11个合法值内、价格为正整数、tokens数量 >= 3

## 状态管理

单一 `PartProvider` (ChangeNotifier) 管理全部状态：
- `_allParts`: 所有配件列表（从DB加载）
- `_build`: Map<String, Part?> 装机选择状态
- `_searchQuery`: 搜索关键词
- `_filterCategory`: 品类筛选

计算属性：
- `filteredParts`: 按搜索+筛选过滤后的配件列表
- `totalPrice`: 装机总价

## 路由设计

不使用命名路由。单 Scaffold + BottomNavigationBar (IndexedStack) 模式，3个Tab页面常驻。
