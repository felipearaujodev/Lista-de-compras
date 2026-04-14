import '../entities/market.dart';
import '../entities/shopping_item.dart';
import '../entities/shopping_list.dart';

abstract class IShoppingRepository {
  Future<List<Market>> getMarkets();
  Future<Market> addMarket(String name);
  
  Future<List<ShoppingList>> getShoppingLists([String? marketId]);
  Future<ShoppingList?> getListById(String listId);
  Future<ShoppingList> createShoppingList(String marketId, String name);
  
  Future<List<ShoppingItem>> getItemsByList(String listId);
  Future<ShoppingItem> addItem(String listId, String name, String category, String aisleNumber);
  Future<ShoppingItem?> updateItemDetails(String itemId, String category, String aisleNumber);
  Future<ShoppingItem?> toggleItemCheck(String itemId);
  Future<void> removeItem(String itemId);
}
