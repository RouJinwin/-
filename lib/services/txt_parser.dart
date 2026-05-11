import '../models/part.dart';

class ParseResult {
  final List<Part> parts;
  final int errorCount;
  final int skippedCount;
  final List<String> errorSamples;

  ParseResult({
    required this.parts,
    this.errorCount = 0,
    this.skippedCount = 0,
    this.errorSamples = const [],
  });
}

class TxtParser {
  static const validCategories = [
    'CPU',
    '主板',
    '散热',
    '内存',
    '硬盘',
    '固态',
    '显卡',
    '电源',
    '机箱',
    '风扇',
    '显示器',
    '配件',
  ];

  static const _categoryAliases = {
    '固态': '硬盘',
  };

  /// 解析 TXT 内容，自动兼容两种格式：
  ///   A) 品类：名称 价格  （中文/英文冒号分隔）
  ///   B) 品类 名称 价格   （纯空格分隔，回退兼容）
  static ParseResult parse(String rawContent) {
    final parts = <Part>[];
    int errors = 0;
    int skipped = 0;
    final errorSamples = <String>[];

    // 去掉 BOM 头
    String content = rawContent;
    if (content.codeUnitAt(0) == 0xFEFF) {
      content = content.substring(1);
    }

    final lines = content.split(RegExp(r'\r?\n'));

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      String? category;
      String? rest;

      // 尝试冒号分隔
      final colonMatch = RegExp(r'[：:：，]').firstMatch(line);
      if (colonMatch != null && colonMatch.start > 0) {
        category = line.substring(0, colonMatch.start).trim();
        rest = line.substring(colonMatch.end).trim();
      } else {
        // 回退：纯空格/Tab分隔格式（品类 名称 价格）
        final tokens = line.split(RegExp(r'\s+'));
        if (tokens.length >= 3) {
          category = tokens.first;
          final priceStr = tokens.last;
          final price = int.tryParse(priceStr);
          if (price != null && price > 0) {
            final name = tokens.sublist(1, tokens.length - 1).join(' ');
            if (name.isNotEmpty && validCategories.contains(category)) {
              final nc = _categoryAliases[category] ?? category;
              parts.add(Part(category: nc, name: name, price: price));
              continue;
            }
          }
        }
        errors++;
        if (errorSamples.length < 3) {
          errorSamples.add(line.length > 60 ? '${line.substring(0, 60)}...' : line);
        }
        continue;
      }

      // 冒号格式解析
      if (category.isEmpty || rest.isEmpty) {
        errors++;
        if (errorSamples.length < 3) errorSamples.add(line);
        continue;
      }

      if (!validCategories.contains(category)) {
        errors++;
        if (errorSamples.length < 3) errorSamples.add(line);
        continue;
      }

      final tokens = rest.split(RegExp(r'\s+'));
      final lastToken = tokens.last;
      final price = int.tryParse(lastToken);

      if (price == null || price <= 0) {
        skipped++;
        continue;
      }

      final name = tokens.sublist(0, tokens.length - 1).join(' ');
      if (name.isEmpty) {
        errors++;
        if (errorSamples.length < 3) errorSamples.add(line);
        continue;
      }

      final normalizedCategory = _categoryAliases[category] ?? category;
      parts.add(Part(category: normalizedCategory, name: name, price: price));
    }

    return ParseResult(
      parts: parts,
      errorCount: errors,
      skippedCount: skipped,
      errorSamples: errorSamples,
    );
  }
}
