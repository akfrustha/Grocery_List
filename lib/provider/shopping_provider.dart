import 'package:flutter/material.dart';
import '../models/shopping_item.dart';
import '../data/shopping_data.dart';

class ShoppingProvider extends ChangeNotifier {
  final List<ShoppingItem> _items = [];

  List<ShoppingItem> get items => List.unmodifiable(_items);

  void loadInitialData() {
    _items.clear();
    _items.addAll(sampleItems());
    notifyListeners();
  }

  void addItem(ShoppingItem item) {
    _items.insert(0, item);
    notifyListeners();
  }

  void updateItem(String id, ShoppingItem updated) {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _items[idx] = updated;
      notifyListeners();
    }
  }

  void togglePurchased(String id) {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final current = _items[idx];
      _items[idx] = current.copyWith(purchased: !current.purchased);
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void clearPurchased() {
    _items.removeWhere((e) => e.purchased);
    notifyListeners();
  }

  int get totalItems => _items.length;
  int get purchasedCount => _items.where((e) => e.purchased).length;
}
