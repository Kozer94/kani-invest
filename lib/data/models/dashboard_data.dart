class DashboardData {
  final double totalInvestment;
  final double currentBalance;
  final double totalProfit;
  final double todayChange;
  final List<Activity> recentActivities;
  final List<QuickAction> quickActions;
  final Map<String, double> investmentDistribution;
  final List<PerformanceData> performanceData;

  DashboardData({
    required this.totalInvestment,
    required this.currentBalance,
    required this.totalProfit,
    required this.todayChange,
    required this.recentActivities,
    required this.quickActions,
    required this.investmentDistribution,
    required this.performanceData,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalInvestment: (json['total_investment'] ?? 0).toDouble(),
      currentBalance: (json['current_balance'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      todayChange: (json['today_change'] ?? 0).toDouble(),
      recentActivities: (json['recent_activities'] as List<dynamic>?)
          ?.map((item) => Activity.fromJson(item))
          .toList() ?? [],
      quickActions: (json['quick_actions'] as List<dynamic>?)
          ?.map((item) => QuickAction.fromJson(item))
          .toList() ?? [],
      investmentDistribution: Map<String, double>.from(
        json['investment_distribution'] ?? {}
      ),
      performanceData: (json['performance_data'] as List<dynamic>?)
          ?.map((item) => PerformanceData.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_investment': totalInvestment,
      'current_balance': currentBalance,
      'total_profit': totalProfit,
      'today_change': todayChange,
      'recent_activities': recentActivities.map((item) => item.toJson()).toList(),
      'quick_actions': quickActions.map((item) => item.toJson()).toList(),
      'investment_distribution': investmentDistribution,
      'performance_data': performanceData.map((item) => item.toJson()).toList(),
    };
  }
}

class Activity {
  final String id;
  final String title;
  final String description;
  final String type;
  final double amount;
  final DateTime timestamp;
  final String icon;

  Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.amount,
    required this.timestamp,
    required this.icon,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? DateTime.now(),
      icon: json['icon']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'icon': icon,
    };
  }
}

class QuickAction {
  final String id;
  final String title;
  final String description;
  final String icon;
  final String route;
  final String color;

  QuickAction({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
    required this.color,
  });

  factory QuickAction.fromJson(Map<String, dynamic> json) {
    return QuickAction(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '',
      route: json['route']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'route': route,
      'color': color,
    };
  }
}

class PerformanceData {
  final String date;
  final double value;
  final double profit;

  PerformanceData({
    required this.date,
    required this.value,
    required this.profit,
  });

  factory PerformanceData.fromJson(Map<String, dynamic> json) {
    return PerformanceData(
      date: json['date']?.toString() ?? '',
      value: (json['value'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'value': value,
      'profit': profit,
    };
  }
}
