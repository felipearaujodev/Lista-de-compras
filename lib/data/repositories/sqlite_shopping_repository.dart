import 'package:uuid/uuid.dart';
import '../../domain/entities/market.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/i_shopping_repository.dart';
import '../database/app_database.dart';
import '../models/market_model.dart';
import '../models/shopping_item_model.dart';
import '../models/shopping_list_model.dart';

class SqliteShoppingRepository implements IShoppingRepository {
  final AppDatabase _appDatabase = AppDatabase.instance;
  final Uuid _uuid = const Uuid();

  @override
  Future<List<Market>> getMarkets() async {
    final db = await _appDatabase.database;
    final maps = await db.query('markets', orderBy: 'createdAt DESC');
    return maps.map<Market>((map) => MarketModel.fromMap(map)).toList();
  }

  @override
  Future<Market> addMarket(String name) async {
    final db = await _appDatabase.database;
    final market = MarketModel(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );
    await db.insert('markets', market.toMap());
    return market;
  }

  @override
  Future<List<ShoppingList>> getShoppingLists([String? marketId]) async {
    final db = await _appDatabase.database;
    List<Map<String, dynamic>> maps;
    if (marketId != null) {
      maps = await db.query(
        'lists',
        where: 'marketId = ?',
        whereArgs: [marketId],
        orderBy: 'createdAt DESC',
      );
    } else {
      maps = await db.query('lists', orderBy: 'createdAt DESC');
    }
    return maps.map<ShoppingList>((map) => ShoppingListModel.fromMap(map)).toList();
  }

  @override
  Future<ShoppingList?> getListById(String listId) async {
    final db = await _appDatabase.database;
    final maps = await db.query(
      'lists',
      where: 'id = ?',
      whereArgs: [listId],
    );
    if (maps.isNotEmpty) {
      return ShoppingListModel.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<ShoppingList> createShoppingList(String marketId, String name) async {
    final db = await _appDatabase.database;
    final list = ShoppingListModel(
      id: _uuid.v4(),
      marketId: marketId,
      name: name,
      createdAt: DateTime.now(),
    );
    await db.insert('lists', list.toMap());
    return list;
  }

  @override
  Future<List<ShoppingItem>> getItemsByList(String listId) async {
    final db = await _appDatabase.database;
    final maps = await db.query(
      'items',
      where: 'listId = ?',
      whereArgs: [listId],
    );
    return maps.map<ShoppingItem>((map) => ShoppingItemModel.fromMap(map)).toList();
  }

  @override
  Future<ShoppingItem> addItem(String listId, String name, String category, String aisleNumber) async {
    final db = await _appDatabase.database;
    final item = ShoppingItemModel(
      id: _uuid.v4(),
      listId: listId,
      name: name,
      category: category,
      aisleNumber: aisleNumber,
      createdAt: DateTime.now(),
    );
    await db.insert('items', item.toMap());
    return item;
  }

  @override
  Future<ShoppingItem?> updateItemDetails(String itemId, String category, String aisleNumber) async {
    final db = await _appDatabase.database;
    await db.update(
      'items',
      {
        'category': category,
        'aisleNumber': aisleNumber,
      },
      where: 'id = ?',
      whereArgs: [itemId],
    );
    
    // Retorna item atualizado buscando pelo ID novamente, por consistencia.
    final maps = await db.query('items', where: 'id = ?', whereArgs: [itemId]);
    if (maps.isNotEmpty) {
      return ShoppingItemModel.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<ShoppingItem?> toggleItemCheck(String itemId) async {
    final db = await _appDatabase.database;
    final maps = await db.query('items', where: 'id = ?', whereArgs: [itemId]);
    if (maps.isNotEmpty) {
      final currentItem = ShoppingItemModel.fromMap(maps.first);
      final newIsChecked = !currentItem.isChecked;
      await db.update(
        'items',
        {'isChecked': newIsChecked ? 1 : 0},
        where: 'id = ?',
        whereArgs: [itemId],
      );
      return currentItem.copyWith(isChecked: newIsChecked);
    }
    return null;
  }

  @override
  Future<void> removeItem(String itemId) async {
    final db = await _appDatabase.database;
    await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }
}
