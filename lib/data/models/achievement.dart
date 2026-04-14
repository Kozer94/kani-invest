class Achievement {
  final String id;
  final String name;
  final String description;
  final String category;
  final int requirement;
  final int currentProgress;
  final DateTime unlockedAt;
  final int pointsReward;
  final String icon;
  
  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.requirement,
    required this.currentProgress,
    required this.unlockedAt,
    this.pointsReward = 0,
    this.icon = '',
  });
  
  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      requirement: json['requirement'] ?? 1,
      currentProgress: json['current_progress'] ?? 0,
      unlockedAt: DateTime.tryParse(json['unlocked_at']?.toString() ?? '') ?? DateTime.now(),
      pointsReward: json['points_reward'] ?? 0,
      icon: json['icon']?.toString() ?? '',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'requirement': requirement,
      'current_progress': currentProgress,
      'unlocked_at': unlockedAt.toIso8601String(),
      'points_reward': pointsReward,
      'icon': icon,
    };
  }
  
  bool get isUnlocked => currentProgress >= requirement;
  double get progressPercentage => requirement > 0 ? (currentProgress / requirement) * 100 : 0;
}
