import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/shopping_provider.dart';
import '../models/shopping_item.dart';
import 'new_item.dart';

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
 List<GroceryItem> _groceryItems =[];

@override
void initState(){
  super.initState();
  _loadItems();
}

  final _loadItems() async{
     final url =Uri.https(
    'cyboflutterproject-default-rtdb.firebaseio.com','shopping-list.json');
   final response = await http.get(url);
   final Map<String,dynamic<String, dynamic>> listData = 
   json.decode(response.body);
   final List<GroceryItem> _loadedItems =[];
        for(final item in listData.entries){
          final category = categories.
          firstWhere(
            (catItem) => catItem.value.title == item.value['category'])
            .value;
          _loadItems.add(
            GroceryItem(
              id: item.key,
              name: item.value['name'],
              quantity: item.value['quantity'],
              category: category,
            ),
          );
  }
  setState(() {
     _groceryItems = _loadedItems;
  });
 

  void _addItem() async{
   final NewItem = await Navigator.of(context).push<GroceryItem>(
      MaterialPageRoute(
        builder: (ctx) =>const  NewItem(),
        ),
    );


  if (NewItem == null){
    return;
  }
  setState((){
    _groceryItem.add(NewItem);
  });
}

void _removeItem(GroceryItem item){
  setState((){
    _groceryItem.remove(item);
  });
}

  @override
  Widget build(BuildContext context) {
    Widget content = const Center(
      child: Text('No items add yet.'));
    if (_groceryItem.isNotEmpty){
      content = ListView.builder(

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery List'),
        actions: [
          IconButton(
            tooltip: 'Clear purchased',
            icon: const Icon(Icons.cleaning_services_outlined),
            onPressed: () {
              Provider.of<ShoppingProvider>(context, listen: false)
                  .clearPurchased();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cleared purchased items')),
              );
            },
          ),
          IconButton(
            tooltip: 'Reload sample',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<ShoppingProvider>(context, listen: false)
                  .loadInitialData();
            },
          ),
        ],
      ),
      body: Column(
        children: const [
          _SummaryCard(),
          Expanded(child: _ItemsList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Add Item'),
        onPressed: () async {
          final newItem = await Navigator.push<ShoppingItem?>(
            context,
            MaterialPageRoute(builder: (_) => const NewItemPage()),
          );
          if (newItem != null) {
            Provider.of<ShoppingProvider>(context, listen: false)
                .addItem(newItem);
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
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShoppingProvider>(context);
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.shopping_bag),
        title: Text('Total: ${provider.totalItems}'),
        subtitle: Text('Purchased: ${provider.purchasedCount}'),
        trailing: IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'You have ${provider.totalItems} items, ${provider.purchasedCount} purchased.'),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ItemsList extends StatelessWidget {
  const _ItemsList();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShoppingProvider>(context);
    final items = provider.items;

    if (items.isEmpty) {
      return const Center(child: Text('No items. Tap + to add.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _GroceryCard(item: item);
      },
    );
  }
}

class _GroceryCard extends StatelessWidget {
  final ShoppingItem item;
  const _GroceryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShoppingProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Row(
          children: [
            // Checkbox column
            Column(
              children: [
                Checkbox(
                  value: item.purchased,
                  onChanged: (_) => provider.togglePurchased(item.id),
                ),
              ],
            ),

            const SizedBox(width: 8),

            // Expanded info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration:
                          item.purchased ? TextDecoration.lineThrough : null,
                      color: item.purchased ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Chip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        label: Text('Qty: ${item.quantity}'),
                      ),
                      const SizedBox(width: 8),
                      if (item.note.isNotEmpty)
                        Expanded(
                          child: Text(
                            item.note,
                            style: TextStyle(
                                color:
                                    item.purchased ? Colors.grey : Colors.black),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Action buttons
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit',
                  onPressed: () async {
                    final updated = await Navigator.push<ShoppingItem?>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NewItemPage(editItem: item),
                      ),
                    );
                    if (updated != null) {
                      provider.updateItem(item.id, updated);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Item updated')),
                      );
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: 'Delete',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete item?'),
                        content:
                            Text('Are you sure you want to delete "${item.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              provider.removeItem(item.id);
                              Navigator.of(ctx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Item removed')),
                              );
                            },
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
