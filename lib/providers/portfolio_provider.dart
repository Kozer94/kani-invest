import 'package:flutter/material.dart';
import '../data/services/portfolio_service.dart';
import '../data/models/portfolio_data.dart';
import '../data/models/investment.dart';
import '../data/models/transaction.dart' as trans;



class PortfolioProvider extends ChangeNotifier {
  final PortfolioService _portfolioService = PortfolioService();
  
  PortfolioData? _portfolioData;
  List<Investment> _investments = [];
List<trans.Transaction> _transactions = [];

  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _lastUpdated;
  
  // Filters
  String _selectedCategory = 'all';
  String _sortBy = 'name';
  bool _sortAscending = true;
  
  // Getters
  PortfolioData? get portfolioData => _portfolioData;
  List<Investment> get investments => _investments;
List<trans.Transaction> get transactions => _transactions;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;
  String get selectedCategory => _selectedCategory;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;
  
  // Portfolio summary getters
  PortfolioSummary? get summary => _portfolioData?.summary;
  List<EarningsRecord> get earningsHistory => _portfolioData?.earningsHistory ?? [];
  List<PortfolioSnapshot> get portfolioHistory => _portfolioData?.portfolioHistory ?? [];
  List<CategoryDistribution> get categoryDistribution => _portfolioData?.categoryDistribution ?? [];
  List<EarningsRecord> get recentEarnings => _portfolioData?.recentEarnings ?? [];
  
  // Portfolio summary
  double get totalPortfolioValue {
    return _investments.fold(0.0, (sum, investment) => sum + (investment).currentValue);
  }
  
  double get totalInvestmentAmount {
    return _investments.fold(0.0, (sum, investment) => sum + (investment).initialAmount);
  }
  
  double get totalProfit {
    return totalPortfolioValue - totalInvestmentAmount;
  }
  
  double get profitPercentage {
    if (totalInvestmentAmount == 0) return 0.0;
    return (totalProfit / totalInvestmentAmount) * 100;
  }
  
  // Fetch portfolio data (includes investments)
  Future<void> fetchPortfolioData({bool forceRefresh = false}) async {
    if (!forceRefresh && _portfolioData != null && _lastUpdated != null) {
      final timeSinceLastUpdate = DateTime.now().difference(_lastUpdated!);
      if (timeSinceLastUpdate.inMinutes < 10) {
        return; // Use cached data
      }
    }
    
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _portfolioService.getPortfolioData();
      
      if (response['success']) {
        _portfolioData = PortfolioData.fromJson(response['data']);
        _investments = _portfolioData!.investments;
        _lastUpdated = DateTime.now();
        _applyFiltersAndSorting();
        notifyListeners();
      } else {
        _errorMessage = response['message'] ?? 'فشل جلب بيانات المحفظة';
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء جلب بيانات المحفظة';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Fetch investments (legacy method for compatibility)
  Future<void> fetchInvestments({bool forceRefresh = false}) async {
    await fetchPortfolioData(forceRefresh: forceRefresh);
  }
  
  // Fetch transactions
  Future<void> fetchTransactions({bool forceRefresh = false}) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _portfolioService.getTransactions();
      
      if (response['success']) {
        final List<dynamic> transactionsJson = response['data'];
        _transactions = transactionsJson
            .map((json) => trans.Transaction.fromJson(json))
            .toList();
        notifyListeners();
      } else {
        _errorMessage = response['message'] ?? 'فشل جلب المعاملات';
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء جلب المعاملات';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Add new investment
  Future<bool> addInvestment(Map<String, dynamic> investmentData) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _portfolioService.addInvestment(investmentData);
      
      if (response['success']) {
        final newInvestment = Investment.fromJson(response['data']);
        _investments.add(newInvestment);
        _applyFiltersAndSorting();
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'فشل إضافة الاستثمار';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء إضافة الاستثمار';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Update investment
  Future<bool> updateInvestment(String investmentId, Map<String, dynamic> investmentData) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _portfolioService.updateInvestment(investmentId, investmentData);
      
      if (response['success']) {
        final updatedInvestment = Investment.fromJson(response['data']);
        final index = _investments.indexWhere((inv) => (inv).id == investmentId);
        if (index != -1) {
          _investments[index] = updatedInvestment;
          _applyFiltersAndSorting();
          notifyListeners();
        }
        return true;
      } else {
        _errorMessage = response['message'] ?? 'فشل تحديث الاستثمار';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء تحديث الاستثمار';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Delete investment
  Future<bool> deleteInvestment(String investmentId) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _portfolioService.deleteInvestment(investmentId);
      
      if (response['success']) {
        _investments.removeWhere((inv) => (inv).id == investmentId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'فشل حذف الاستثمار';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء حذف الاستثمار';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Set filters
  void setCategoryFilter(String category) {
    _selectedCategory = category;
    _applyFiltersAndSorting();
    notifyListeners();
  }
  
  void setSortBy(String sortBy, {bool ascending = true}) {
    _sortBy = sortBy;
    _sortAscending = ascending;
    _applyFiltersAndSorting();
    notifyListeners();
  }
  
  // Apply filters and sorting
  void _applyFiltersAndSorting() {
    var filteredInvestments = List<Investment>.from(_investments);
    
    // Apply category filter
    if (_selectedCategory != 'all') {
      filteredInvestments = filteredInvestments
          .where((inv) => (inv).category == _selectedCategory)
          .toList();
    }
    
    // Apply sorting
    filteredInvestments.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case 'name':
          comparison = (a).name.compareTo((b).name);
          break;
        case 'value':
          comparison = (a).currentValue.compareTo((b).currentValue);
          break;
        case 'profit':
          comparison = (a).profit.compareTo((b).profit);
          break;
        case 'date':
          comparison = (a).purchaseDate.compareTo((b).purchaseDate);
          break;
        case 'category':
          comparison = (a).category.compareTo((b).category);
          break;
      }
      
      return _sortAscending ? comparison : -comparison;
    });
    
    _investments = filteredInvestments;
  }
  
  // Get investments by category
  Map<String, List<Investment>> getInvestmentsByCategory() {
    final Map<String, List<Investment>> categoryMap = {};
    
    for (final investment in _investments) {
      if (!categoryMap.containsKey(investment.category)) {
        categoryMap[investment.category] = [];
      }
      categoryMap[investment.category]!.add(investment);
    }
    
    return categoryMap;
  }
  
  // Get category distribution
  Map<String, double> getCategoryDistribution() {
    final Map<String, double> distribution = {};
    
    for (final investment in _investments) {
      final inv = investment;
      if (!distribution.containsKey(inv.category)) {
        distribution[inv.category] = 0.0;
      }
      distribution[inv.category] = distribution[inv.category]! + inv.currentValue;
    }
    
    return distribution;
  }
  
  // Get best performing investments
  List<Investment> getBestPerformingInvestments({int limit = 5}) {
    final sortedInvestments = List<Investment>.from(_investments);
    sortedInvestments.sort((a, b) => (b).profitPercentage.compareTo((a).profitPercentage));
    return sortedInvestments.take(limit).toList();
  }
  
  // Get worst performing investments
  List<Investment> getWorstPerformingInvestments({int limit = 5}) {
    final sortedInvestments = List<Investment>.from(_investments);
    sortedInvestments.sort((a, b) => (a).profitPercentage.compareTo((b).profitPercentage));
    return sortedInvestments.take(limit).toList();
  }
  
  // Refresh data
  Future<void> refreshData() async {
    await fetchPortfolioData(forceRefresh: true);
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
  
  // Clear data
  void clearData() {
    _portfolioData = null;
    _investments.clear();
    _transactions.clear();
    _lastUpdated = null;
    _errorMessage = null;
    notifyListeners();
  }
  
  // Reset filters
  void resetFilters() {
    _selectedCategory = 'all';
    _sortBy = 'name';
    _sortAscending = true;
    _applyFiltersAndSorting();
    notifyListeners();
  }
}
