class ShoppingList {
  final String id;
  final String marketId;
  final String name;
  final DateTime createdAt;
  final bool isArchived;

  ShoppingList({
    required this.id,
    required this.marketId,
    required this.name,
    required this.createdAt,
    this.isArchived = false,
  });
}
