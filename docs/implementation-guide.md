# 分步执行指南

## 执行原则

1. **每阶段只做一件事** — 完成并验证后再进入下一阶段
2. **每步产出可测试** — 不积压未验证的代码
3. **从地基到屋顶** — 数据层 → 状态层 → UI层 → 打磨层
4. **遇到阻塞先解决** — 不带着问题往前走

---

## 阶段 0：项目初始化

**目标：** 项目骨架和规范文档就位

### 0.1 创建规范文档
- [x] docs/requirements.md
- [x] docs/tech-spec.md
- [x] docs/design-spec.md
- [x] docs/implementation-guide.md

### 0.2 创建开发日志
- [x] devlog/ 文件夹
- [x] 2026-05-10.md 首日日志

### 0.3 创建 CLAUDE.md
- [x] 项目指引文件

### 0.4 创建 Flutter 工程
- [ ] pubspec.yaml
- [ ] lib/main.dart 入口占位
- [ ] analysis_options.yaml

**验证：** 项目结构完整，文档齐全

---

## 阶段 1：数据层

**目标：** 数据模型、数据库、解析器全部就位

### 1.1 数据模型
- [ ] lib/models/part.dart

### 1.2 数据库层
- [ ] lib/database/database_helper.dart

### 1.3 解析器
- [ ] lib/services/txt_parser.dart
- [ ] test/txt_parser_test.dart

**验证：** `flutter test` 解析器测试通过

---

## 阶段 2：状态管理

**目标：** Provider 就位，App有导航壳可启动

### 2.1 状态管理
- [ ] lib/providers/part_provider.dart

### 2.2 应用入口
- [ ] lib/main.dart
- [ ] lib/app.dart（含底部导航、主题）

**验证：** App启动，3个Tab可切换

---

## 阶段 3：导入功能

**目标：** 第一个完整功能上线

### 3.1 导入页面
- [ ] lib/screens/import_screen.dart

### 3.2 端到端测试
- [ ] 准备示例TXT文件
- [ ] 导入测试

**验证：** 选择TXT → 显示导入统计 → 数据库有数据

---

## 阶段 4：配件库浏览

**目标：** 查看、搜索、筛选、删除配件

### 4.1 复用组件
- [ ] lib/widgets/part_card.dart
- [ ] lib/widgets/category_chips.dart
- [ ] lib/widgets/search_bar_widget.dart

### 4.2 配件库页面
- [ ] lib/screens/library_screen.dart

**验证：** 搜索可用、筛选可用、删除可用

---

## 阶段 5：装机搭配

**目标：** 核心功能 — 选配+报价

### 5.1 复用组件
- [ ] lib/widgets/build_slot.dart
- [ ] lib/widgets/price_bar.dart

### 5.2 装机页面
- [ ] lib/screens/builder_screen.dart

**验证：** 11个品类可选、总价实时更新、可删除更换

---

## 阶段 6：导出与打磨

**目标：** 导出功能 + UI打磨 + APK构建

### 6.1 导出
- [ ] 导出配件库为TXT

### 6.2 空状态
- [ ] 各页面空状态引导

### 6.3 UI打磨
- [ ] 颜色统一、间距对齐、细节完善

### 6.4 构建
- [ ] `flutter build apk --debug`

**验证：** APK构建成功，全流程手动测试通过
