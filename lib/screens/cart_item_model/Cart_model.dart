class Cart {
  late final int? id;
  final String? itemID;
  final String? itemName;
  final int? itemPrice;
  final int? quantity;
  final String? image;

  Cart({
    required this.id,
    required this.itemID,
    required this.itemName,
    required this.itemPrice,
    required this.quantity,
    required this.image,
  });

  Cart.fromMap(Map<dynamic, dynamic> res)
      : id = res['id'],
        itemID = res['itemId'],
        itemName = res['itemName'],
        itemPrice = res['itemPrice'],
        quantity = res['quantity'],
        image = res['image']; // fixed: was res['quantity']

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'itemID': itemID,
      'itemName': itemName,
      'itemPrice': itemPrice,
      'quantity': quantity,
      'image': image,
    };
  }

  /// Returns a copy of this Cart item with updated fields.
  /// Useful for changing quantity without rebuilding the whole object.
  Cart copyWith({
    int? id,
    String? itemID,
    String? itemName,
    int? itemPrice,
    int? quantity,
    String? image,
  }) {
    return Cart(
      id: id ?? this.id,
      itemID: itemID ?? this.itemID,
      itemName: itemName ?? this.itemName,
      itemPrice: itemPrice ?? this.itemPrice,
      quantity: quantity ?? this.quantity,
      image: image ?? this.image,
    );
  }

  /// Total price for this line item (price * quantity).
  int get totalPrice => (itemPrice ?? 0) * (quantity ?? 1);
}