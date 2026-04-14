class Transaction {
  final String id;
  final String investmentId;
  final String type;
  final double amount;
  final double price;
  final int quantity;
  final DateTime timestamp;
  final String status;
  final String notes;
  final Map<String, dynamic> metadata;

  Transaction({
    required this.id,
    required this.investmentId,
    required this.type,
    required this.amount,
    required this.price,
    required this.quantity,
    required this.timestamp,
    this.status = 'completed',
    this.notes = '',
    this.metadata = const {},
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id']?.toString() ?? '',
      investmentId: json['investment_id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? DateTime.now(),
      status: json['status']?.toString() ?? 'completed',
      notes: json['notes']?.toString() ?? '',
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'investment_id': investmentId,
      'type': type,
      'amount': amount,
      'price': price,
      'quantity': quantity,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      'notes': notes,
      'metadata': metadata,
    };
  }

  Transaction copyWith({
    String? id,
    String? investmentId,
    String? type,
    double? amount,
    double? price,
    int? quantity,
    DateTime? timestamp,
    String? status,
    String? notes,
    Map<String, dynamic>? metadata,
  }) {
    return Transaction(
      id: id ?? this.id,
      investmentId: investmentId ?? this.investmentId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isBuy => type.toLowerCase() == 'buy';
  bool get isSell => type.toLowerCase() == 'sell';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isPending => status.toLowerCase() == 'pending';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Transaction && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Transaction(id: $id, type: $type, amount: $amount, status: $status)';
  }
}
