class CartItem {
  final String id;
  final String productId;
  final String name;
  final double price;
  int quantity;
  final String image;
  final DateTime addedAt;
  
  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    this.quantity = 1,
    required this.image,
    required this.addedAt,
  });
  
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
      image: json['image']?.toString() ?? '',
      addedAt: DateTime.tryParse(json['added_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'image': image,
      'added_at': addedAt.toIso8601String(),
    };
  }
  
  CartItem copyWith({
    String? id,
    String? productId,
    String? name,
    double? price,
    int? quantity,
    String? image,
    DateTime? addedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      image: image ?? this.image,
      addedAt: addedAt ?? this.addedAt,
    );
  }
  
  double get totalPrice => price * quantity;
}
