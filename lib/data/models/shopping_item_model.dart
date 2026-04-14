import '../../domain/entities/shopping_item.dart';

class ShoppingItemModel extends ShoppingItem {
  ShoppingItemModel({
    required super.id,
    required super.listId,
    required super.name,
    required super.category,
    super.aisleNumber = '',
    super.isChecked = false,
    required super.createdAt,
  });

  factory ShoppingItemModel.fromMap(Map<String, dynamic> map) {
    return ShoppingItemModel(
      id: map['id'] as String,
      listId: map['listId'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      aisleNumber: map['aisleNumber'] as String,
      isChecked: (map['isChecked'] as int) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listId': listId,
      'name': name,
      'category': category,
      'aisleNumber': aisleNumber,
      'isChecked': isChecked ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
