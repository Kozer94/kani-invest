class Challenge {
  final String id;
  final String name;
  final String description;
  final String category;
  final int targetCount;
  final int currentProgress;
  final DateTime createdAt;
  final DateTime? completedAt;
  final int pointsReward;
  final int experienceReward;
  final bool isActive;
  
  Challenge({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.targetCount,
    required this.currentProgress,
    required this.createdAt,
    this.completedAt,
    this.pointsReward = 0,
    this.experienceReward = 0,
    this.isActive = true,
  });
  
  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      targetCount: json['target_count'] ?? 1,
      currentProgress: json['current_progress'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      completedAt: json['completed_at'] != null 
          ? DateTime.tryParse(json['completed_at']) 
          : null,
      pointsReward: json['points_reward'] ?? 0,
      experienceReward: json['experience_reward'] ?? 0,
      isActive: json['is_active'] ?? true,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'target_count': targetCount,
      'current_progress': currentProgress,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'points_reward': pointsReward,
      'experience_reward': experienceReward,
      'is_active': isActive,
    };
  }
  
  bool get isCompleted => completedAt != null;
  double get progressPercentage => targetCount > 0 ? (currentProgress / targetCount) * 100 : 0;
}
