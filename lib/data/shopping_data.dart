import '../models/shopping_item.dart';

String _genId() => DateTime.now().microsecondsSinceEpoch.toString();

List<ShoppingItem> sampleItems() {
  // Using readonly sample items
  return [
    ShoppingItem(id: _genId(), name: 'Milk', quantity: 2, note: '2L pack'),
    ShoppingItem(id: _genId(), name: 'Eggs', quantity: 12, note: 'Large'),
    ShoppingItem(id: _genId(), name: 'Bread', quantity: 1, note: 'Whole wheat'),
    ShoppingItem(id: _genId(), name: 'Apples', quantity: 6),
    ShoppingItem(id: _genId(), name: 'Rice', quantity: 1, note: '5kg bag'),
  ];
}
