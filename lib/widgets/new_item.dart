import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
//import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shopping_list/models/shopping_item.dart';
import 'package:shopping_list/models/grocery_item.dart';

class NewItem extends StatefulWidget {
  const NewItem({super.key});

  @override
  State<NewItem> createState() => _NewItemState();
}

class _NewItemState extends State<NewItem> {
  final _formKey = GlobalKey<FormState>();
  var _enteredName ='';
  var _enterQuantity = 1;
  var _selectedCategory = categories[Categories.vegetables]!;

  void _saveItem() async {
    if( _formKey.currentState!.validate()){
        _formKey.currentState!.save();
        final url =Uri.https('cyboflutterproject-default-rtdb.firebaseio.com','shopping-list.json');
      final response = await http.post(
          url,
          headers: {'Content-Type':'application/json'},
          body: json.encoder(
            {
            'name': _enteredName,
            'quantity': _enterQuantity,
            'category': _selectedCategory,
          },
          
        ),
          
        );
       final Map<String, dynamic> resData = json.decode(response.body);

       if(!context.mounted){
        return;
       }

        Navigator.of(context).pop(
          GroceryItem(
            id: resData['name'],
            name: _enteredName,
            quantity:_enterQuantity,
            Category:_selectedCategory,
            ),
            );
     
    }
    
  }
   
    
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                maxLength: 50,
                decoration: const InputDecoration(labelText: 'Item Name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name.';
                  }
                  return null;
                },
                onSaved: (value) {
                  _enteredName = value!;
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                initialValue: '1',
                validator: (value) {
                  if (value == null ||
                      int.tryParse(value) == null ||
                      int.parse(value) <= 0) {
                    return 'Please enter a valid quantity.';
                  }
                  return null;
                },
                onSaved: (value) {
                  _enterQuantity = int.parse(value!);
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveItem,
                child: const Text('Add Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}