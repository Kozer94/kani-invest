class Game {
  final String id;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final String iconUrl;
  final int playCount;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic> metadata;

  Game({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.imageUrl = '',
    this.iconUrl = '',
    this.playCount = 0,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isActive = true,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.metadata = const {},
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString() ?? '',
      iconUrl: json['icon_url']?.toString() ?? json['icon']?.toString() ?? '',
      playCount: json['play_count'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: json['review_count'] ?? 0,
      isFeatured: json['is_featured'] ?? false,
      isActive: json['is_active'] ?? true,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'image_url': imageUrl,
      'image': imageUrl, // For backward compatibility
      'icon_url': iconUrl,
      'icon': iconUrl, // For backward compatibility
      'play_count': playCount,
      'rating': rating,
      'review_count': reviewCount,
      'is_featured': isFeatured,
      'is_active': isActive,
      'tags': tags,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'metadata': metadata,
    };
  }

  Game copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? imageUrl,
    String? iconUrl,
    int? playCount,
    double? rating,
    int? reviewCount,
    bool? isFeatured,
    bool? isActive,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return Game(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      iconUrl: iconUrl ?? this.iconUrl,
      playCount: playCount ?? this.playCount,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFeatured: isFeatured ?? this.isFeatured,
      isActive: isActive ?? this.isActive,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Game && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Game(id: $id, name: $name, category: $category, rating: $rating)';
  }
}

class Challenge {
  final String id;
  final String name;
  final String description;
  final String category;
  final int targetCount;
  final int currentProgress;
  final int pointsReward;
  final int experienceReward;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final List<String> tags;
  final Map<String, dynamic> metadata;

  Challenge({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.targetCount,
    required this.currentProgress,
    required this.pointsReward,
    required this.experienceReward,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.tags = const [],
    this.metadata = const {},
  });

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      targetCount: json['target_count'] ?? 0,
      currentProgress: json['current_progress'] ?? 0,
      pointsReward: json['points_reward'] ?? 0,
      experienceReward: json['experience_reward'] ?? 0,
      startDate: DateTime.tryParse(json['start_date']?.toString() ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['end_date']?.toString() ?? '') ?? DateTime.now().add(const Duration(days: 30)),
      isActive: json['is_active'] ?? true,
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
      'target_count': targetCount,
      'current_progress': currentProgress,
      'points_reward': pointsReward,
      'experience_reward': experienceReward,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive,
      'tags': tags,
      'metadata': metadata,
    };
  }

  bool get isCompleted => currentProgress >= targetCount;
  double get progressPercentage => targetCount > 0 ? currentProgress / targetCount : 0.0;
  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get isUpcoming => DateTime.now().isBefore(startDate);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Challenge && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Challenge(id: $id, name: $name, progress: $currentProgress/$targetCount)';
  }
}

class Achievement {
  final String id;
  final String name;
  final String description;
  final String category;
  final int requirement;
  final int currentProgress;
  final int pointsReward;
  final String iconUrl;
  final String imageUrl;
  final bool isHidden;
  final List<String> tags;
  final DateTime unlockedAt;
  final Map<String, dynamic> metadata;

  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.requirement,
    required this.currentProgress,
    required this.pointsReward,
    this.iconUrl = '',
    this.imageUrl = '',
    this.isHidden = false,
    this.tags = const [],
    DateTime? unlockedAt,
    this.metadata = const {},
  }) : unlockedAt = unlockedAt ?? DateTime.now();

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      requirement: json['requirement'] ?? 0,
      currentProgress: json['current_progress'] ?? 0,
      pointsReward: json['points_reward'] ?? 0,
      iconUrl: json['icon_url']?.toString() ?? json['icon']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString() ?? '',
      isHidden: json['is_hidden'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
      unlockedAt: DateTime.tryParse(json['unlocked_at']?.toString() ?? '') ?? DateTime.now(),
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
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
      'points_reward': pointsReward,
      'icon_url': iconUrl,
      'icon': iconUrl, // For backward compatibility
      'image_url': imageUrl,
      'image': imageUrl, // For backward compatibility
      'is_hidden': isHidden,
      'tags': tags,
      'unlocked_at': unlockedAt.toIso8601String(),
      'metadata': metadata,
    };
  }

  bool get isUnlocked => currentProgress >= requirement;
  double get progressPercentage => requirement > 0 ? currentProgress / requirement : 0.0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Achievement && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Achievement(id: $id, name: $name, progress: $currentProgress/$requirement)';
  }
}
