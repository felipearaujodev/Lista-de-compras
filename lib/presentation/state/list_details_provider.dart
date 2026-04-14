import 'package:flutter/foundation.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/i_shopping_repository.dart';
import '../../domain/usecases/clone_previous_list_items_usecase.dart';

class ListDetailsProvider extends ChangeNotifier {
  final String listId;
  final IShoppingRepository repository;
  late final ClonePreviousListItemsUseCase cloneUseCase;

  ShoppingList? list;
  List<ShoppingItem> items = [];
  bool isLoading = true;

  ListDetailsProvider({required this.listId, required this.repository}) {
    cloneUseCase = ClonePreviousListItemsUseCase(repository);
    loadData();
  }

  Future<void> loadData() async {
    isLoading = true;
    notifyListeners();

    list = await repository.getListById(listId);
    if (list != null) {
      items = await repository.getItemsByList(listId);
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> copyPreviousItems() async {
    if (list == null) return;
    final success = await cloneUseCase.execute(list!.marketId, list!.id);
    if (success) {
      await loadData();
    }
  }

  Future<void> toggleCheck(String itemId) async {
    await repository.toggleItemCheck(itemId);
    await loadData();
  }

  Future<void> removeItem(String itemId) async {
    await repository.removeItem(itemId);
    await loadData();
  }

  Future<void> addItem(String name, String category, String aisleNumber) async {
    await repository.addItem(listId, name, category, aisleNumber);
    await loadData();
  }

  Future<void> updateItemDetails(String itemId, String category, String aisleNumber) async {
    await repository.updateItemDetails(itemId, category, aisleNumber);
    await loadData();
  }
}
