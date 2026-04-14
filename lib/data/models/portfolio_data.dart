import '../models/investment.dart';

class PortfolioData {
  final User user;
  final PortfolioSummary summary;
  final List<Investment> investments;
  final List<EarningsRecord> earningsHistory;
  final List<PortfolioSnapshot> portfolioHistory;
  final List<CategoryDistribution> categoryDistribution;
  final List<EarningsRecord> recentEarnings;
  final DateTime lastUpdated;

  PortfolioData({
    required this.user,
    required this.summary,
    required this.investments,
    required this.earningsHistory,
    required this.portfolioHistory,
    required this.categoryDistribution,
    required this.recentEarnings,
    required this.lastUpdated,
  });

  factory PortfolioData.fromJson(Map<String, dynamic> json) {
    return PortfolioData(
      user: User.fromJson(json['user']),
      summary: PortfolioSummary.fromJson(json['summary']),
      investments: (json['investments'] as List<dynamic>?)
          ?.map((item) => Investment.fromJson(item))
          .toList() ?? [],
      earningsHistory: (json['earnings_history'] as List<dynamic>?)
          ?.map((item) => EarningsRecord.fromJson(item))
          .toList() ?? [],
      portfolioHistory: (json['portfolio_history'] as List<dynamic>?)
          ?.map((item) => PortfolioSnapshot.fromJson(item))
          .toList() ?? [],
      categoryDistribution: (json['category_distribution'] as List<dynamic>?)
          ?.map((item) => CategoryDistribution.fromJson(item))
          .toList() ?? [],
      recentEarnings: (json['recent_earnings'] as List<dynamic>?)
          ?.map((item) => EarningsRecord.fromJson(item))
          .toList() ?? [],
      lastUpdated: DateTime.tryParse(json['last_updated']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'summary': summary.toJson(),
      'investments': investments.map((item) => item.toJson()).toList(),
      'earnings_history': earningsHistory.map((item) => item.toJson()).toList(),
      'portfolio_history': portfolioHistory.map((item) => item.toJson()).toList(),
      'category_distribution': categoryDistribution.map((item) => item.toJson()).toList(),
      'recent_earnings': recentEarnings.map((item) => item.toJson()).toList(),
      'last_updated': lastUpdated.toIso8601String(),
    };
  }
}

class PortfolioSummary {
  final double totalInvested;
  final double currentValue;
  final double totalProfit;
  final double profitPercentage;
  final double todayEarnings;
  final int activeInvestments;
  final int totalInvestments;

  PortfolioSummary({
    required this.totalInvested,
    required this.currentValue,
    required this.totalProfit,
    required this.profitPercentage,
    required this.todayEarnings,
    required this.activeInvestments,
    required this.totalInvestments,
  });

  factory PortfolioSummary.fromJson(Map<String, dynamic> json) {
    return PortfolioSummary(
      totalInvested: (json['total_invested'] ?? 0).toDouble(),
      currentValue: (json['current_value'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      profitPercentage: (json['profit_percentage'] ?? 0).toDouble(),
      todayEarnings: (json['today_earnings'] ?? 0).toDouble(),
      activeInvestments: json['active_investments'] ?? 0,
      totalInvestments: json['total_investments'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_invested': totalInvested,
      'current_value': currentValue,
      'total_profit': totalProfit,
      'profit_percentage': profitPercentage,
      'today_earnings': todayEarnings,
      'active_investments': activeInvestments,
      'total_investments': totalInvestments,
    };
  }

  bool get isProfitable => totalProfit > 0;
  bool get isLoss => totalProfit < 0;
  bool get isStable => totalProfit == 0;
}

class EarningsRecord {
  final double amount;
  final double percentageChange;
  final DateTime date;
  final String type;
  final String? investmentName;
  final String? notes;

  EarningsRecord({
    required this.amount,
    required this.percentageChange,
    required this.date,
    required this.type,
    this.investmentName,
    this.notes,
  });

  factory EarningsRecord.fromJson(Map<String, dynamic> json) {
    return EarningsRecord(
      amount: (json['amount'] ?? 0).toDouble(),
      percentageChange: (json['percentage_change'] ?? 0).toDouble(),
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      type: json['type']?.toString() ?? '',
      investmentName: json['investment_name']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'percentage_change': percentageChange,
      'date': date.toIso8601String(),
      'type': type,
      'investment_name': investmentName,
      'notes': notes,
    };
  }

  bool get isPositive => amount > 0;
  bool get isNegative => amount < 0;
}

class PortfolioSnapshot {
  final DateTime date;
  final double totalValue;
  final double totalProfit;
  final double profitPercentage;

  PortfolioSnapshot({
    required this.date,
    required this.totalValue,
    required this.totalProfit,
    required this.profitPercentage,
  });

  factory PortfolioSnapshot.fromJson(Map<String, dynamic> json) {
    return PortfolioSnapshot(
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      totalValue: (json['total_value'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      profitPercentage: (json['profit_percentage'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'total_value': totalValue,
      'total_profit': totalProfit,
      'profit_percentage': profitPercentage,
    };
  }
}

class CategoryDistribution {
  final String category;
  final int count;
  final double totalValue;
  final double totalInvested;
  final double totalProfit;
  final double profitPercentage;

  CategoryDistribution({
    required this.category,
    required this.count,
    required this.totalValue,
    required this.totalInvested,
    required this.totalProfit,
    required this.profitPercentage,
  });

  factory CategoryDistribution.fromJson(Map<String, dynamic> json) {
    return CategoryDistribution(
      category: json['category']?.toString() ?? '',
      count: json['count'] ?? 0,
      totalValue: (json['total_value'] ?? 0).toDouble(),
      totalInvested: (json['total_invested'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      profitPercentage: (json['profit_percentage'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'count': count,
      'total_value': totalValue,
      'total_invested': totalInvested,
      'total_profit': totalProfit,
      'profit_percentage': profitPercentage,
    };
  }

  String get displayName {
    switch (category) {
      case 'stocks':
        return 'الأسهم';
      case 'bonds':
        return 'السندات';
      case 'real_estate':
        return 'العقارات';
      case 'crypto':
        return 'العملات الرقمية';
      case 'commodities':
        return 'السلع';
      case 'other':
        return 'أخرى';
      default:
        return category;
    }
  }
}

class User {
  final String id;
  final String name;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}

