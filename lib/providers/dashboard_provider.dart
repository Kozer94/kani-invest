import 'package:flutter/material.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/models/dashboard_data.dart';
import '../core/exceptions/app_exceptions.dart';

class DashboardProvider extends ChangeNotifier {
  
  DashboardData? _dashboardData;
  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _lastUpdated;
  
  // Getters
  DashboardData? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;
  
  // Fetch dashboard data
  Future<void> fetchDashboardData({bool forceRefresh = false}) async {
    // Check if we can use cached data
    if (!forceRefresh && _dashboardData != null && _lastUpdated != null) {
      final timeSinceLastUpdate = DateTime.now().difference(_lastUpdated!);
      if (timeSinceLastUpdate.inMinutes < 5) {
        return; // Use cached data
      }
    }
    
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final data = await DashboardRepository.getDashboardData();
      _dashboardData = data;
      _lastUpdated = DateTime.now();
      notifyListeners();
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on UnauthorisedException {
      _errorMessage = 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';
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
  
  // Refresh dashboard data
  Future<void> refreshDashboardData() async {
    await fetchDashboardData(forceRefresh: true);
  }
  
  // Get specific dashboard metrics
  double get totalInvestment => _dashboardData?.totalInvestment ?? 0.0;
  double get currentBalance => _dashboardData?.currentBalance ?? 0.0;
  double get totalProfit => _dashboardData?.totalProfit ?? 0.0;
  double get todayChange => _dashboardData?.todayChange ?? 0.0;
  double get profitPercentage {
    if (totalInvestment == 0) return 0.0;
    return (totalProfit / totalInvestment) * 100;
  }
  
  // Get recent activities
  List<Activity> get recentActivities => _dashboardData?.recentActivities ?? [];
  
  // Get quick actions
  List<QuickAction> get quickActions => _dashboardData?.quickActions ?? [];
  
  // Get investment distribution
  Map<String, double> get investmentDistribution {
    if (_dashboardData == null) return {};
    return _dashboardData!.investmentDistribution;
  }
  
  // Get performance data for charts
  List<PerformanceData> get performanceData => _dashboardData?.performanceData ?? [];
  
  // Check if data is fresh
  bool get isDataFresh {
    if (_lastUpdated == null) return false;
    final timeSinceLastUpdate = DateTime.now().difference(_lastUpdated!);
    return timeSinceLastUpdate.inMinutes < 5;
  }
  
  // Get summary text
  String getSummaryText() {
    if (_dashboardData == null) return 'لا توجد بيانات';
    
    final profitText = profitPercentage >= 0 ? 'ربح' : 'خسارة';
    final profitValue = profitPercentage.abs().toStringAsFixed(2);
    return '$profitValue% $profitText اليوم';
  }
  
  // Get profit/loss color
  Color getProfitLossColor() {
    if (todayChange >= 0) {
      return Colors.green;
    } else {
      return Colors.red;
    }
  }
  
  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  // Clear dashboard data
  void clearDashboardData() {
    _dashboardData = null;
    _lastUpdated = null;
    _errorMessage = null;
    notifyListeners();
  }
}
