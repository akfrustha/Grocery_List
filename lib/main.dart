import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider/shopping_provider.dart';
import 'widgets/grocery_list.dart';

void main() {
  runApp(const ShoppingApp());
}

class ShoppingApp extends StatelessWidget {
  const ShoppingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShoppingProvider()..loadInitialData(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Grocery Shopping',
        theme: ThemeData(
          primarySwatch: Colors.teal,
          useMaterial3: false,
        ),
        home: const GroceryListPage(),
      ),
    );
  }
}
