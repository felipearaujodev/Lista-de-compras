import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/sqlite_shopping_repository.dart';
import '../state/list_details_provider.dart';

const List<String> commonCategories = [
  "Hortifruti e Frios",
  "Açougue e Laticínios",
  "Padaria e Doces",
  "Bebidas",
  "Grãos e Mercearia",
  "Produtos de Limpeza",
  "Higiene Pessoal",
  "Outros"
];

class ListDetailsPage extends StatelessWidget {
  final String listId;
  final String listName;

  const ListDetailsPage({super.key, required this.listId, required this.listName});

  @override
  Widget build(BuildContext context) {
    // Instantiate provider with SQLite repository
    return ChangeNotifierProvider(
      create: (_) => ListDetailsProvider(
        listId: listId,
        repository: SqliteShoppingRepository(),
      ),
      child: _ListDetailsView(listName: listName),
    );
  }
}

class _ListDetailsView extends StatelessWidget {
  final String listName;

  const _ListDetailsView({required this.listName});

  void _showAddItemDialog(BuildContext context) {
    final provider = context.read<ListDetailsProvider>();
    final nameController = TextEditingController();
    final aisleController = TextEditingController();
    String category = commonCategories[4]; // Default "Grãos e Mercearia"

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Adicionar Produto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nome do Produto *', hintText: 'Ex: Arroz 5kg'),
                    autofocus: true,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: aisleController,
                    decoration: const InputDecoration(labelText: 'Número do Corredor (Opcional)', hintText: 'Ex: 6'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    value: category,
                    items: commonCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setState(() => category = val!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
              FilledButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  if (name.isNotEmpty) {
                    provider.addItem(name, category, aisleController.text.trim());
                    Navigator.pop(context);
                  }
                },
                child: const Text('Adicionar'),
              ),
            ],
          );
        });
      },
    );
  }

  void _showEditItemDialog(BuildContext context, dynamic item) {
    final provider = context.read<ListDetailsProvider>();
    final aisleController = TextEditingController(text: item.aisleNumber);
    String category = commonCategories.contains(item.category) ? item.category : 'Outros';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Text('Editar: ${item.name}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: aisleController,
                    decoration: const InputDecoration(labelText: 'Número do Corredor', hintText: 'Ex: 6'),
                    keyboardType: TextInputType.number,
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    value: category,
                    items: commonCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setState(() => category = val!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
              FilledButton(
                onPressed: () {
                  provider.updateItemDetails(item.id, category, aisleController.text.trim());
                  Navigator.pop(context);
                },
                child: const Text('Salvar'),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(listName),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Clonar da compra anterior',
            onPressed: () {
              context.read<ListDetailsProvider>().copyPreviousItems();
            },
          ),
        ],
      ),
      body: Consumer<ListDetailsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Sua lista está vazia.\nUse o botão + para adicionar produtos ou clique no ícone de copiar no topo para puxar de uma lista anterior.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                ),
              ),
            );
          }

          // Agrupar itens por categoria
          final Map<String, List<dynamic>> groupedItems = {};
          for (var item in provider.items) {
            final cat = item.category.isEmpty ? 'Outros' : item.category;
            groupedItems.putIfAbsent(cat, () => []).add(item);
          }

          final sortedCategories = groupedItems.keys.toList()..sort();

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80), // Espaço pro FAB
            itemCount: sortedCategories.length,
            itemBuilder: (context, index) {
              final category = sortedCategories[index];
              final items = groupedItems[category]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Theme.of(context).brightness == Brightness.dark 
                           ? Colors.grey.shade800 
                           : Colors.grey.shade200,
                    child: Text(
                      category,
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  ...items.map((item) {
                    return ListTile(
                      leading: Checkbox(
                        value: item.isChecked,
                        onChanged: (_) => provider.toggleCheck(item.id),
                      ),
                      title: Text(
                        item.name,
                        style: TextStyle(
                          decoration: item.isChecked ? TextDecoration.lineThrough : null,
                          color: item.isChecked 
                                 ? Theme.of(context).colorScheme.onSurface.withOpacity(0.38) 
                                 : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      subtitle: item.aisleNumber.isNotEmpty
                          ? Text('Corredor ${item.aisleNumber}')
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            color: Colors.grey,
                            onPressed: () => _showEditItemDialog(context, item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            color: Colors.grey,
                            onPressed: () => provider.removeItem(item.id),
                          ),
                        ],
                      ),
                      onTap: () => provider.toggleCheck(item.id),
                    );
                  }).toList()
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
