import '../repositories/i_shopping_repository.dart';

class ClonePreviousListItemsUseCase {
  final IShoppingRepository repository;

  ClonePreviousListItemsUseCase(this.repository);

  Future<bool> execute(String marketId, String currentListId) async {
    final allLists = await repository.getShoppingLists(marketId);

    // Encontra listas anteriores do mesmo mercado, excluindo a atual e ordernando pela mais recente
    final prevLists = allLists.where((l) => l.id != currentListId).toList();
    prevLists.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (prevLists.isNotEmpty) {
      final prevItems = await repository.getItemsByList(prevLists.first.id);
      
      // Itera recursivamente (ou em loop) para adicionar itens a lista atual
      for (var item in prevItems) {
        await repository.addItem(
          currentListId, 
          item.name, 
          item.category, 
          item.aisleNumber
        );
      }
      return true;
    }
    
    return false;
  }
}
