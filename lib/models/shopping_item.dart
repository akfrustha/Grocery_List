class ShoppingItem {
  final String id;
  final String name;
  final int quantity;
  final String note;
  final bool purchased;

  ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.note = '',
    this.purchased = false,
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    int? quantity,
    String? note,
    bool? purchased,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      purchased: purchased ?? this.purchased,
    );
  }
}
