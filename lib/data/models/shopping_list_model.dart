import '../../domain/entities/shopping_list.dart';

class ShoppingListModel extends ShoppingList {
  ShoppingListModel({
    required super.id,
    required super.marketId,
    required super.name,
    required super.createdAt,
    super.isArchived = false,
  });

  factory ShoppingListModel.fromMap(Map<String, dynamic> map) {
    return ShoppingListModel(
      id: map['id'] as String,
      marketId: map['marketId'] as String,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isArchived: (map['isArchived'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'marketId': marketId,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'isArchived': isArchived ? 1 : 0,
    };
  }
}
