import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_list/widgets/item_tile.dart';
//import 'package:shopping_list/widgets/item_tile.dart';
import '../provider/shopping_provider.dart';
//import 'package:shopping_list/widgets/item_tile.dart';
import '../models/shopping_item.dart';
import 'add_item_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  
  get Provider => null;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShoppingProvider>(context);
    final items = provider.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        actions: [
          IconButton(
            tooltip: 'Clear purchased',
            icon: const Icon(Icons.cleaning_services),
            onPressed: () {
              provider.clearPurchased();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cleared purchased items')),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          _SummaryCard(provider: provider),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No items. Add some!'))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return ItemTile(
                        item: item,
                        onToggle: (id) => provider.togglePurchased(id),
                        onDelete: (id) {
                          provider.removeItem(id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Item removed')),
                          );
                        },
                        onEdit: (it) async {
                          final updated = await Navigator.push<ShoppingItem?>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddItemScreen(editItem: it),
                            ),
                          );
                          if (updated != null) {
                            provider.updateItem(it.id, updated);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
        onPressed: () async {
          final newItem = await Navigator.push<ShoppingItem?>(
            context,
            MaterialPageRoute(builder: (_) => const AddItemScreen()),
          );
          if (newItem != null) {
            provider.addItem(newItem);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Item added')),
            );
          }
        },
      ),
    );
  }
}



class _SummaryCard extends StatelessWidget {
  final ShoppingProvider provider;
  const _SummaryCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        leading: const Icon(Icons.shopping_cart),
        title: Text('Total: ${provider.totalItems}'),
        subtitle: Text('Purchased: ${provider.purchasedCount}'),
        trailing: IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: provider.loadInitialData,
        ),
      ),
    );
  }
}
