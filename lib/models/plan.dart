class PlanItem {
  final int? id;
  final int planId;
  final String category;
  final String partName;
  final int partPrice;

  const PlanItem({
    this.id,
    required this.planId,
    required this.category,
    required this.partName,
    required this.partPrice,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'plan_id': planId,
      'category': category,
      'part_name': partName,
      'part_price': partPrice,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory PlanItem.fromMap(Map<String, dynamic> map) => PlanItem(
        id: map['id'] as int?,
        planId: map['plan_id'] as int,
        category: map['category'] as String,
        partName: map['part_name'] as String,
        partPrice: map['part_price'] as int,
      );
}

class Plan {
  final int? id;
  final String name;
  final String? imagePath;
  final DateTime createdAt;
  final List<PlanItem> items;

  Plan({
    this.id,
    required this.name,
    this.imagePath,
    DateTime? createdAt,
    this.items = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  int get totalPrice =>
      items.fold(0, (sum, i) => sum + i.partPrice);

  Plan copyWith({
    int? id,
    String? name,
    String? imagePath,
    List<PlanItem>? items,
  }) =>
      Plan(
        id: id ?? this.id,
        name: name ?? this.name,
        imagePath: imagePath ?? this.imagePath,
        createdAt: createdAt,
        items: items ?? this.items,
      );

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Plan.fromMap(Map<String, dynamic> map, {List<PlanItem> items = const []}) =>
      Plan(
        id: map['id'] as int?,
        name: map['name'] as String,
        imagePath: map['image_path'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        items: items,
      );
}
