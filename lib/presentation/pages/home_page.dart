import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/shopping_provider.dart';
import '../state/theme_provider.dart';
import 'list_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _showNewMarketDialog(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Novo Mercado'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Nome do Mercado',
              hintText: 'Ex: Supermercado Central...',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  context.read<ShoppingProvider>().addMarket(name);
                  Navigator.pop(context);
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  void _showNewListDialog(
    BuildContext context,
    String marketId,
    bool hasPrevious,
  ) {
    final nameController = TextEditingController();
    bool importPrevious = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Nova Lista de Compras'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nome da Lista *',
                      hintText: 'Ex: Compra do Mês...',
                    ),
                    autofocus: true,
                  ),
                  if (hasPrevious) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Importar lista anterior?',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'A nova lista começará já preenchida com os produtos da sua última compra neste mercado.',
                      style: TextStyle(fontSize: 12),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                          value: true,
                          groupValue: importPrevious,
                          onChanged: (val) =>
                              setState(() => importPrevious = val!),
                        ),
                        const Text('Sim'),
                        Radio<bool>(
                          value: false,
                          groupValue: importPrevious,
                          onChanged: (val) =>
                              setState(() => importPrevious = val!),
                        ),
                        const Text('Não'),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      final provider = context.read<ShoppingProvider>();
                      final newList = await provider.createShoppingList(
                        marketId,
                        name,
                        hasPrevious ? importPrevious : false,
                      );
                      if (context.mounted) {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ListDetailsPage(
                              listId: newList.id,
                              listName: newList.name,
                            ),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Criar Lista'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Compras'),
        leading: const Icon(Icons.shopping_cart),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () {
                  themeProvider.toggleTheme(!isDark);
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<ShoppingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Listas Recentes',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (provider.lists.isEmpty)
                const Text('Nenhuma lista encontrada.')
              else
                ...provider.lists.map((list) {
                  final markets = provider.markets.where(
                    (m) => m.id == list.marketId,
                  );
                  final marketName = markets.isNotEmpty
                      ? markets.first.name
                      : 'Desconhecido';

                  return Card(
                    child: ListTile(
                      title: Text(
                        list.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(marketName),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ListDetailsPage(
                              listId: list.id,
                              listName: list.name,
                            ),
                          ),
                        );
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            color: Colors.grey,
                            onPressed: () => {},
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            color: Colors.grey,
                            onPressed: () => {},
                          ),
                        ],
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 24),
              const Text(
                'Meus Mercados',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (provider.markets.isEmpty)
                const Text('Nenhum mercado cadastrado.')
              else
                ...provider.markets.map((market) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.store),
                      title: Text(
                        market.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: FilledButton.icon(
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Nova Lista'),
                        onPressed: () {
                          final hasPrevious = provider.lists.any(
                            (l) => l.marketId == market.id,
                          );
                          _showNewListDialog(context, market.id, hasPrevious);
                        },
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewMarketDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
