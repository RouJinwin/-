import 'package:flutter_test/flutter_test.dart';
import 'package:diypc/models/part.dart';

void main() {
  test('Part 模型创建和序列化', () {
    final part = Part(category: 'CPU', name: 'i7-13700K', price: 2999);

    final map = part.toMap();
    expect(map['category'], 'CPU');
    expect(map['name'], 'i7-13700K');
    expect(map['price'], 2999);

    final fromMap = Part.fromMap(map);
    expect(fromMap.category, 'CPU');
    expect(fromMap.name, 'i7-13700K');
    expect(fromMap.price, 2999);
  });
}
