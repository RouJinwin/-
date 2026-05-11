/// 配件数据模型
class Part {
  final int? id;
  final String category;
  final String name;
  final int price;
  final DateTime createdAt;

  Part({
    this.id,
    required this.category,
    required this.name,
    required this.price,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime(2025, 1, 1);

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'category': category,
      'name': name,
      'price': price,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Part.fromMap(Map<String, dynamic> map) {
    return Part(
      id: map['id'] as int?,
      category: map['category'] as String,
      name: map['name'] as String,
      price: map['price'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Part copyWith({int? id, String? category, String? name, int? price}) {
    return Part(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name ?? this.name,
      price: price ?? this.price,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Part &&
          id == other.id &&
          category == other.category &&
          name == other.name &&
          price == other.price;

  @override
  int get hashCode => Object.hash(id, category, name, price);

  @override
  String toString() => 'Part(id:$id, $category, $name, ¥$price)';
}
