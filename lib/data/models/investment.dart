class Investment {
  final String id;
  final String name;
  final String description;
  final String category;
  final double initialAmount;
  final double currentValue;
  final double profit;
  final double profitPercentage;
  final DateTime purchaseDate;
  final DateTime lastUpdated;
  final String status;
  final List<String> tags;
  final Map<String, dynamic> metadata;

  Investment({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.initialAmount,
    required this.currentValue,
    required this.profit,
    required this.profitPercentage,
    required this.purchaseDate,
    required this.lastUpdated,
    this.status = 'active',
    this.tags = const [],
    this.metadata = const {},
  });

  factory Investment.fromJson(Map<String, dynamic> json) {
    return Investment(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      initialAmount: (json['initial_amount'] ?? 0).toDouble(),
      currentValue: (json['current_value'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
      profitPercentage: (json['profit_percentage'] ?? 0).toDouble(),
      purchaseDate: DateTime.tryParse(json['purchase_date']?.toString() ?? '') ?? DateTime.now(),
      lastUpdated: DateTime.tryParse(json['last_updated']?.toString() ?? '') ?? DateTime.now(),
      status: json['status']?.toString() ?? 'active',
      tags: List<String>.from(json['tags'] ?? []),
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'initial_amount': initialAmount,
      'current_value': currentValue,
      'profit': profit,
      'profit_percentage': profitPercentage,
      'purchase_date': purchaseDate.toIso8601String(),
      'last_updated': lastUpdated.toIso8601String(),
      'status': status,
      'tags': tags,
      'metadata': metadata,
    };
  }

  Investment copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? initialAmount,
    double? currentValue,
    double? profit,
    double? profitPercentage,
    DateTime? purchaseDate,
    DateTime? lastUpdated,
    String? status,
    List<String>? tags,
    Map<String, dynamic>? metadata,
  }) {
    return Investment(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      initialAmount: initialAmount ?? this.initialAmount,
      currentValue: currentValue ?? this.currentValue,
      profit: profit ?? this.profit,
      profitPercentage: profitPercentage ?? this.profitPercentage,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      status: status ?? this.status,
      tags: tags ?? this.tags,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isProfitable => profit > 0;
  bool get isLoss => profit < 0;
  bool get isStable => profit == 0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Investment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  // Getter methods for UI compatibility
  String get categoryDisplayName => category;
  int get daysInvested => DateTime.now().difference(purchaseDate).inDays;
  DateTime get createdAt => purchaseDate;

  @override
  String toString() {
    return 'Investment(id: $id, name: $name, category: $category, profit: $profit)';
  }
}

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
