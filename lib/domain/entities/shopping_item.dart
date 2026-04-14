class ShoppingItem {
  final String id;
  final String listId;
  final String name;
  final String category;
  final String aisleNumber;
  final bool isChecked;
  final DateTime createdAt;

  ShoppingItem({
    required this.id,
    required this.listId,
    required this.name,
    required this.category,
    this.aisleNumber = '',
    this.isChecked = false,
    required this.createdAt,
  });

  // Utilizado para poder criar uma cópia com isChecked = false
  ShoppingItem copyWith({
    String? id,
    String? listId,
    String? name,
    String? category,
    String? aisleNumber,
    bool? isChecked,
    DateTime? createdAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      category: category ?? this.category,
      aisleNumber: aisleNumber ?? this.aisleNumber,
      isChecked: isChecked ?? this.isChecked,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
