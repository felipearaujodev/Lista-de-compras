import 'package:flutter/foundation.dart';
import '../../domain/entities/market.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/i_shopping_repository.dart';
import '../../domain/usecases/clone_previous_list_items_usecase.dart';

class ShoppingProvider extends ChangeNotifier {
  final IShoppingRepository repository;
  late final ClonePreviousListItemsUseCase cloneUseCase;

  List<Market> markets = [];
  List<ShoppingList> lists = [];

  bool isLoading = false;

  ShoppingProvider(this.repository) {
    cloneUseCase = ClonePreviousListItemsUseCase(repository);
  }

  Future<void> loadHomeData() async {
    isLoading = true;
    notifyListeners();

    markets = await repository.getMarkets();
    lists = await repository.getShoppingLists();

    isLoading = false;
    notifyListeners();
  }

  Future<void> addMarket(String name) async {
    await repository.addMarket(name);
    await loadHomeData();
  }

  Future<ShoppingList> createShoppingList(String marketId, String name, bool importPrevious) async {
    final newList = await repository.createShoppingList(marketId, name);
    
    if (importPrevious) {
      await cloneUseCase.execute(marketId, newList.id);
    }
    
    await loadHomeData();
    return newList;
  }
}
