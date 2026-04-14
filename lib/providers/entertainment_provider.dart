import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/entertainment_service.dart';
import '../data/models/game.dart' hide Challenge, Achievement;
import '../data/models/challenge.dart';
import '../data/models/achievement.dart';
import '../core/exceptions/app_exceptions.dart';

class EntertainmentProvider extends ChangeNotifier {
  final EntertainmentService _entertainmentService = EntertainmentService();
  
  List<Game> _games = [];
  List<Challenge> _challenges = [];
  List<Achievement> _achievements = [];
  Map<String, dynamic> _userStats = {};
  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _lastUpdated;
  
  // User game data
  int _userPoints = 0;
  int _userLevel = 1;
  int _userExperience = 0;
  List<String> _completedChallenges = [];
  List<String> _unlockedAchievements = [];
  
  // Getters
  List<Game> get games => _games;
  List<Challenge> get challenges => _challenges;
  List<Achievement> get achievements => _achievements;
  Map<String, dynamic> get userStats => _userStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;
  int get userPoints => _userPoints;
  int get userLevel => _userLevel;
  int get userExperience => _userExperience;
  List<String> get completedChallenges => _completedChallenges;
  List<String> get unlockedAchievements => _unlockedAchievements;
  
  // Experience calculations
  int get experienceForNextLevel => _userLevel * 1000;
  int get experienceProgress => (_userExperience / experienceForNextLevel * 100).round();
  bool get canLevelUp => _userExperience >= experienceForNextLevel;
  
  // Fetch games
  Future<void> fetchGames({bool forceRefresh = false}) async {
    if (!forceRefresh && _games.isNotEmpty && _lastUpdated != null) {
      final timeSinceLastUpdate = DateTime.now().difference(_lastUpdated!);
      if (timeSinceLastUpdate.inMinutes < 30) {
        return; // Use cached data
      }
    }
    
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _entertainmentService.getGames();
      final List<dynamic> gamesJson = response['data'];
      _games = gamesJson.map((json) => Game.fromJson(json)).toList();
      _lastUpdated = DateTime.now();
      notifyListeners();
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on ServerException {
      _errorMessage = 'مشكلة في السيرفر. يرجى المحاولة لاحقاً.';
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Fetch challenges
  Future<void> fetchChallenges({bool forceRefresh = false}) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _entertainmentService.getChallenges();
      final List<dynamic> challengesJson = response['data'];
      _challenges = challengesJson.map((json) => Challenge.fromJson(json)).toList();
      notifyListeners();
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on ServerException {
      _errorMessage = 'مشكلة في السيرفر. يرجى المحاولة لاحقاً.';
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Fetch achievements
  Future<void> fetchAchievements({bool forceRefresh = false}) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _entertainmentService.getAchievements();
      final List<dynamic> achievementsJson = response['data'];
      _achievements = achievementsJson.map((json) => Achievement.fromJson(json)).toList();
      notifyListeners();
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on ServerException {
      _errorMessage = 'مشكلة في السيرفر. يرجى المحاولة لاحقاً.';
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Fetch user stats
  Future<void> fetchUserStats({bool forceRefresh = false}) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _entertainmentService.getUserStats();
      _userStats = response['data'] ?? {};
      _userPoints = (_userStats['points'] as num?)?.toInt() ?? 0;
      _userLevel = (_userStats['level'] as num?)?.toInt() ?? 1;
      _userExperience = (_userStats['experience'] as num?)?.toInt() ?? 0;
      _completedChallenges = List<String>.from(_userStats['completed_challenges'] ?? []);
      _unlockedAchievements = List<String>.from(_userStats['unlocked_achievements'] ?? []);
      notifyListeners();
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on ServerException {
      _errorMessage = 'مشكلة في السيرفر. يرجى المحاولة لاحقاً.';
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Play game
  Future<Map<String, dynamic>> playGame(String gameId, Map<String, dynamic> gameData) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _entertainmentService.playGame(gameId, gameData);
      
      if (response['success']) {
        // Update user stats
        if (response['points_earned'] != null) {
          _userPoints += (response['points_earned'] as num).toInt();
        }
        if (response['experience_earned'] != null) {
          _userExperience += (response['experience_earned'] as num).toInt();
          
          // Check for level up
          if (canLevelUp) {
            _userExperience -= experienceForNextLevel;
            _userLevel++;
          }
        }
        
        await _saveUserStatsToPreferences();
        notifyListeners();
      } else {
        _errorMessage = response['message'] ?? 'فشل لعب اللعبة';
        notifyListeners();
      }
      
      return response;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء لعب اللعبة';
      notifyListeners();
      return {'success': false, 'message': _errorMessage};
    } finally {
      _setLoading(false);
    }
  }
  
  // Complete challenge
  Future<bool> completeChallenge(String challengeId, Map<String, dynamic> challengeData) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _entertainmentService.completeChallenge(challengeId, challengeData);
      
      if (response['success']) {
        // Mark challenge as completed
        if (!_completedChallenges.contains(challengeId)) {
          _completedChallenges.add(challengeId);
        }
        
        // Update rewards
        if (response['points_earned'] != null) {
          _userPoints += (response['points_earned'] as num).toInt();
        }
        if (response['experience_earned'] != null) {
          _userExperience += (response['experience_earned'] as num).toInt();
          
          // Check for level up
          if (canLevelUp) {
            _userExperience -= experienceForNextLevel;
            _userLevel++;
          }
        }
        
        await _saveUserStatsToPreferences();
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'فشل إكمال التحدي';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء إكمال التحدي';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Unlock achievement
  Future<bool> unlockAchievement(String achievementId) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _entertainmentService.unlockAchievement(achievementId);
      
      if (response['success']) {
        // Mark achievement as unlocked
        if (!_unlockedAchievements.contains(achievementId)) {
          _unlockedAchievements.add(achievementId);
        }
        
        // Update rewards
        if (response['points_earned'] != null) {
          _userPoints += (response['points_earned'] as num).toInt();
        }
        
        await _saveUserStatsToPreferences();
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'فشل فتح الإنجاز';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء فتح الإنجاز';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Get available challenges
  List<Challenge> get availableChallenges {
    return _challenges.where((challenge) =>
        !_completedChallenges.contains((challenge).id) &&
        (challenge).isActive
    ).toList();
  }
  
  // Get completed challenges
  List<Challenge> get completedChallengesList {
    return _challenges.where((challenge) =>
        _completedChallenges.contains((challenge).id)
    ).toList();
  }
  
  // Get available achievements
  List<Achievement> get availableAchievements {
    return _achievements.where((achievement) =>
        !_unlockedAchievements.contains((achievement).id)
    ).toList();
  }
  
  // Get unlocked achievements
  List<Achievement> get unlockedAchievementsList {
    return _achievements.where((achievement) =>
        _unlockedAchievements.contains(achievement.id)
    ).toList();
  }
  
  // Get games by category
  List<Game> getGamesByCategory(String category) {
    if (category == 'all') {
      return _games;
    }
    return _games.where((game) => game.category == category).toList();
  }
  
  // Get featured games
  List<Game> get featuredGames {
    return _games.where((game) => game.isFeatured).toList();
  }
  
  // Get popular games
  List<Game> get popularGames {
    final sortedGames = List<Game>.from(_games);
    sortedGames.sort((a, b) => b.playCount.compareTo(a.playCount));
    return sortedGames.take(10).toList();
  }
  
  // Get newest games
  List<Game> get newestGames {
    final sortedGames = List<Game>.from(_games);
    sortedGames.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedGames.take(10).toList();
  }
  
  // Check if challenge is completed
  bool isChallengeCompleted(String challengeId) {
    return _completedChallenges.contains(challengeId);
  }
  
  // Check if achievement is unlocked
  bool isAchievementUnlocked(String achievementId) {
    return _unlockedAchievements.contains(achievementId);
  }
  
  // Get challenge progress
  double getChallengeProgress(String challengeId) {
    final challenge = _challenges.firstWhere(
      (c) => (c).id == challengeId,
      orElse: () => Challenge(id: '', name: '', description: '', category: 'general', targetCount: 1, currentProgress: 0, createdAt: DateTime.now()),
    );
    return (challenge).currentProgress / (challenge).targetCount;
  }
  
  // Get achievement progress
  double getAchievementProgress(String achievementId) {
    final achievement = _achievements.firstWhere(
      (a) => a.id == achievementId,
      orElse: () => Achievement(id: '', name: '', description: '', category: 'general', requirement: 1, currentProgress: 0, unlockedAt: DateTime.now()),
    );
    return (achievement).currentProgress / (achievement).requirement;
  }
  
  // Refresh all data
  Future<void> refreshAllData() async {
    await Future.wait([
      fetchGames(forceRefresh: true),
      fetchChallenges(forceRefresh: true),
      fetchAchievements(forceRefresh: true),
      fetchUserStats(forceRefresh: true),
    ]);
  }
  
  // Load saved data
  Future<void> loadSavedData() async {
    await _loadUserStatsFromPreferences();
  }
  
  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  Future<void> _saveUserStatsToPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_points', _userPoints);
    await prefs.setInt('user_level', _userLevel);
    await prefs.setInt('user_experience', _userExperience);
    await prefs.setStringList('completed_challenges', _completedChallenges);
    await prefs.setStringList('unlocked_achievements', _unlockedAchievements);
  }
  
  Future<void> _loadUserStatsFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _userPoints = prefs.getInt('user_points') ?? 0;
      _userLevel = prefs.getInt('user_level') ?? 1;
      _userExperience = prefs.getInt('user_experience') ?? 0;
      _completedChallenges = prefs.getStringList('completed_challenges') ?? [];
      _unlockedAchievements = prefs.getStringList('unlocked_achievements') ?? [];
      notifyListeners();
    } catch (e) {
      // Handle error silently
    }
  }
  
  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  // Clear data
  void clearData() {
    _games.clear();
    _challenges.clear();
    _achievements.clear();
    _userStats.clear();
    _lastUpdated = null;
    _errorMessage = null;
    notifyListeners();
  }
  
  // Reset user progress (for testing)
  void resetUserProgress() {
    _userPoints = 0;
    _userLevel = 1;
    _userExperience = 0;
    _completedChallenges.clear();
    _unlockedAchievements.clear();
    _saveUserStatsToPreferences();
    notifyListeners();
  }
}
