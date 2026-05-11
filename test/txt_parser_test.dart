import 'package:flutter_test/flutter_test.dart';
import 'package:diypc/services/txt_parser.dart';

void main() {
  group('TxtParser - 冒号分隔格式', () {
    test('解析单行配件（中文冒号）', () {
      final result = TxtParser.parse('CPU：AMD R5 5600（散片） 680');

      expect(result.errorCount, 0);
      expect(result.skippedCount, 0);
      expect(result.parts.length, 1);
      expect(result.parts.first.category, 'CPU');
      expect(result.parts.first.name, 'AMD R5 5600（散片）');
      expect(result.parts.first.price, 680);
    });

    test('解析单行配件（英文冒号）', () {
      final result = TxtParser.parse('CPU:AMD R5 5600 680');

      expect(result.errorCount, 0);
      expect(result.parts.length, 1);
      expect(result.parts.first.category, 'CPU');
      expect(result.parts.first.name, 'AMD R5 5600');
      expect(result.parts.first.price, 680);
    });

    test('解析多行配件（用户真实格式）', () {
      const content = '''
CPU：AMD R5 5600（散片）      680
散热：九州风神 玄冰400V5/无光（AG400V5/无光）      68
主板：微星A520M-A PRO      319
内存：自备
显卡：RTX3070-8G（二手）      1568
风扇：赠送无光机箱风扇*1
''';

      final result = TxtParser.parse(content);

      expect(result.errorCount, 0);
      expect(result.skippedCount, 2); // 自备 + 赠送
      expect(result.parts.length, 4);
      expect(result.parts[0].name, 'AMD R5 5600（散片）');
      expect(result.parts[1].name, '九州风神 玄冰400V5/无光（AG400V5/无光）');
    });

    test('名称包含加号等特殊字符', () {
      final result = TxtParser.parse(
          '风扇：乔思伯ZA360 反叶*1+乔思伯ZA240 反叶*1+风扇集线器 179+109+49+30      367');

      expect(result.errorCount, 0);
      expect(result.parts.length, 1);
      expect(result.parts.first.price, 367);
      expect(result.parts.first.name,
          '乔思伯ZA360 反叶*1+乔思伯ZA240 反叶*1+风扇集线器 179+109+49+30');
    });

    test('固态品类映射为硬盘', () {
      final result = TxtParser.parse('固态：佰维NV7200 1T M.2/PCIE4.0 读7000~写6000      989');

      expect(result.errorCount, 0);
      expect(result.parts.length, 1);
      expect(result.parts.first.category, '硬盘');
    });

    test('跳过空行', () {
      const content = '''
CPU：AMD R5 5600 680

主板：微星A520M-A PRO      319
''';

      final result = TxtParser.parse(content);

      expect(result.errorCount, 0);
      expect(result.parts.length, 2);
    });

    test('末位不是数字→跳过（无价格）', () {
      final result = TxtParser.parse('内存：自备');

      expect(result.skippedCount, 1);
      expect(result.parts.length, 0);
      expect(result.errorCount, 0);
    });

    test('价格为0或负数→跳过', () {
      final r1 = TxtParser.parse('CPU：测试 0');
      final r2 = TxtParser.parse('CPU：测试 -100');

      expect(r1.skippedCount, 1);
      expect(r2.skippedCount, 1);
    });

    test('没有冒号→回退空格分隔格式', () {
      final result = TxtParser.parse('CPU 测试 2999');

      expect(result.errorCount, 0);
      expect(result.parts.length, 1);
      expect(result.parts.first.name, '测试');
      expect(result.parts.first.price, 2999);
    });

    test('品类不合法→格式错误', () {
      final result = TxtParser.parse('鼠标：罗技G502 399');

      expect(result.errorCount, 1);
      expect(result.parts.length, 0);
    });

    test('多空格/Tab分隔价格', () {
      final result = TxtParser.parse('CPU：i7-13700K\t\t\t2999');

      expect(result.errorCount, 0);
      expect(result.parts.length, 1);
      expect(result.parts.first.price, 2999);
    });

    test('混合有效/跳过/错误', () {
      const content = '''
CPU：AMD R5 5600 680
散热：
主板：微星A520M-A PRO      319
无效行没有冒号
内存：自备
显卡：RTX3070 1568
''';

      final result = TxtParser.parse(content);

      expect(result.errorCount, 2); // 散热: (名称为空) + 无效行
      expect(result.skippedCount, 1); // 自备
      expect(result.parts.length, 3); // CPU + 主板 + 显卡
    });
  });
}
