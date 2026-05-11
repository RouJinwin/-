# UI设计规范

## 色彩系统

| 用途 | 色值 | 说明 |
|------|------|------|
| 主色 Primary | `#64B5F6` | 浅蓝，AppBar、选中态、主按钮、价格高亮 |
| 主色深色 Primary Dark | `#42A5F5` | 按钮按下态 |
| 主色浅色 Primary Light | `#BBDEFB` | 选中背景、标签背景 |
| 背景色 Background | `#F5F7FA` | 页面背景，浅灰不刺眼 |
| 表面色 Surface | `#FFFFFF` | 卡片、列表项背景 |
| 文字主色 On Surface | `#212121` | 标题、正文 |
| 文字次要 On Surface | `#757575` | 副文本、提示 |
| 错误色 Error | `#E53935` | 删除按钮、错误提示 |
| 成功色 Success | `#43A047` | 导入成功统计 |

## 排版

| 层级 | 字号 | 字重 | 用途 |
|------|------|------|------|
| headlineSmall | 24sp | 400 | 页面标题 |
| titleMedium | 16sp | 500 | 配件名称 |
| titleSmall | 14sp | 500 | 品类标题 |
| bodyMedium | 14sp | 400 | 正文、价格 |
| bodySmall | 12sp | 400 | 辅助文字 |
| headlineMedium | 28sp | 600 | 总价数字（PriceBar） |

## 间距规范

- 页面水平边距: 16px
- 卡片内边距: 12-16px
- 组件间垂直间距: 8px（紧凑）、12px（标准）、16px（分组间隔）
- 卡片圆角: 12px
- 按钮圆角: 8px

## 组件规范

### 底部导航 (NavigationBar)
- Material 3 NavigationBar
- 3个导航项：装机(build_circle) / 配件库(inventory_2) / 导入(upload_file)
- 选中项使用主色 #64B5F6
- 标签使用小号字体

### 卡片 (Card)
- elevation: 1
- 圆角: 12px
- 背景: #FFFFFF
- 内边距: 12-16px

### 按钮
- 主按钮：填充主色背景 + 白色文字
- 次级按钮：主色边框 + 主色文字（OutlinedButton）
- 删除按钮：红色文字或图标

### 配件选择槽 (BuildSlot)
- 左侧品类图标 + 名称
- 右侧：未选择时显示"未选择"灰色文字 + 选择按钮；已选择时显示配件名+价格 + 删除/更换图标

### 总价栏 (PriceBar)
- 固定于页面底部
- 左侧"总价"标签 + 右侧大号价格数字
- 背景白色，上方有微阴影

### 搜索栏 (SearchBar)
- Material 3 SearchBar 或 TextField
- 带搜索图标和清除按钮
- 输入时 300ms 防抖

## 空状态设计

- 图标 + 提示文字 + 引导按钮
- 配件库为空："配件库为空，请先导入配件" + 跳转导入按钮
- 装机无配件："请先在配件库中导入配件" + 跳转导入按钮
- 搜索结果为空："未找到匹配的配件"

## 图标

使用 Material Icons（内置，无需额外资源）：
- 装机: Icons.build_circle_outlined / build_circle
- 配件库: Icons.inventory_2_outlined / inventory_2
- 导入: Icons.upload_file_outlined / upload_file
- CPU: Icons.memory
- 主板: Icons.developer_board
- 散热: Icons.ac_unit
- 内存: Icons.sd_storage
- 固态: Icons.storage
- 显卡: Icons.videocam
- 电源: Icons.power
- 机箱: Icons.computer
- 风扇: Icons.air
- 显示器: Icons.tv
- 配件: Icons.extension
- 搜索: Icons.search
- 删除: Icons.delete_outline
- 导出: Icons.file_download_outlined
