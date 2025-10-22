import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/shopping_item.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

final _uuid = Uuid();

class AddItemScreen extends StatefulWidget {
  final ShoppingItem? editItem;
  const AddItemScreen({super.key, this.editItem});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}
class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _noteController;
  bool _purchased = false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.editItem?.name ?? '');
    _quantityController =
        TextEditingController(text: widget.editItem?.quantity.toString() ?? '1');
    _noteController = TextEditingController(text: widget.editItem?.note ?? '');
    _purchased = widget.editItem?.purchased ?? false;
  }

  String _genId() => _uuid.v4();

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() async {
  if (!_formKey.currentState!.validate()) return;

  final name = _nameController.text.trim();
  final qty = int.tryParse(_quantityController.text.trim()) ?? 1;
  final note = _noteController.text.trim();

  final url = Uri.https(
    'cyboflutterproject-default-rtdb.firebaseio.com',
    'shopping-list.json',
  );

  await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'name': name,
      'quantity': qty,
      'note': note,
      'purchased': _purchased,
    }),
  );

  final item = ShoppingItem(
    id: widget.editItem?.id ?? _genId(),
    name: name,
    quantity: qty,
    note: note,
    purchased: _purchased,
  );

  Navigator.of(context).pop(item); // ✅ return to list
}

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editItem != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Item' : 'Add Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) return 'Enter valid quantity';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                    onPressed: _save,
                      child: Text(isEditing ? 'Save changes' : 'Add item'),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
