import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/store_service.dart';
import '../data/models/product.dart' hide CartItem;
import '../data/models/cart_item.dart';

class StoreProvider extends ChangeNotifier {
  final StoreService _storeService = StoreService();
  
  List<Product> _products = [];
  List<CartItem> _cartItems = [];
  List<Product> _wishlist = [];
  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _lastUpdated;
  
  // Filters
  String _selectedCategory = 'all';
  double _minPrice = 0.0;
  double _maxPrice = 10000.0;
  String _sortBy = 'name';
  bool _sortAscending = true;
  String _searchQuery = '';
  
  // Getters
  List<Product> get products => _products;
  List<CartItem> get cartItems => _cartItems;
  List<Product> get wishlist => _wishlist;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;
  String get selectedCategory => _selectedCategory;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;
  String get searchQuery => _searchQuery;
  
  // Cart summary
  int get cartItemCount => _cartItems.fold(0, (sum, item) => sum + (item).quantity);
  double get cartTotal => _cartItems.fold(0.0, (sum, item) => sum + ((item).price * (item).quantity));
  double get cartSubtotal => cartTotal;
  double get cartTax => cartTotal * 0.15; // 15% tax
  double get cartGrandTotal => cartSubtotal + cartTax;
  
  // Fetch products
  Future<void> fetchProducts({bool forceRefresh = false}) async {
    if (!forceRefresh && _products.isNotEmpty && _lastUpdated != null) {
      final timeSinceLastUpdate = DateTime.now().difference(_lastUpdated!);
      if (timeSinceLastUpdate.inMinutes < 15) {
        return; // Use cached data
      }
    }
    
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _storeService.getProducts();
      
      if (response['success']) {
        final List<dynamic> productsJson = response['data'];
        _products = productsJson.map((json) => Product.fromJson(json)).toList();
        _lastUpdated = DateTime.now();
        _applyFiltersAndSorting();
        notifyListeners();
      } else {
        _errorMessage = response['message'] ?? 'فشل جلب المنتجات';
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء جلب المنتجات';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Add to cart
  Future<bool> addToCart(String productId, int quantity) async {
    _errorMessage = null;
    
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      
      // Check if item already in cart
      final existingItemIndex = _cartItems.indexWhere((item) => (item).productId == productId);
      
      if (existingItemIndex != -1) {
        // Update quantity
        _cartItems[existingItemIndex] = _cartItems[existingItemIndex].copyWith(quantity: _cartItems[existingItemIndex].quantity + quantity);
      } else {
        // Add new item
        final cartItem = CartItem(
          id: product.id,
          productId: productId,
          name: product.name,
          price: product.price,
          quantity: quantity,
          image: product.imageUrl,
          addedAt: DateTime.now(),
        );
        _cartItems.add(cartItem);
      }
      
      await _saveCartToPreferences();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'فشل إضافة المنتج للسلة';
      notifyListeners();
      return false;
    }
  }
  
  // Update cart item quantity
  Future<bool> updateCartItemQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      return removeFromCart(productId);
    }
    
    _errorMessage = null;
    
    try {
      final itemIndex = _cartItems.indexWhere((item) => item.productId == productId);
      if (itemIndex != -1) {
        _cartItems[itemIndex] = _cartItems[itemIndex].copyWith(quantity: quantity);
        await _saveCartToPreferences();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'فشل تحديث كمية المنتج';
      notifyListeners();
      return false;
    }
  }
  
  // Remove from cart
  Future<bool> removeFromCart(String productId) async {
    _errorMessage = null;
    
    try {
      _cartItems.removeWhere((item) => (item).productId == productId);
      await _saveCartToPreferences();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'فشل إزالة المنتج من السلة';
      notifyListeners();
      return false;
    }
  }
  
  // Clear cart
  Future<bool> clearCart() async {
    _errorMessage = null;
    
    try {
      _cartItems.clear();
      await _saveCartToPreferences();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'فشل تفريغ السلة';
      notifyListeners();
      return false;
    }
  }
  
  // Add to wishlist
  Future<bool> addToWishlist(String productId) async {
    _errorMessage = null;
    
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      
      if (!_wishlist.any((p) => p.id == productId)) {
        _wishlist.add(product);
        await _saveWishlistToPreferences();
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'فشل إضافة المنتج للمفضلة';
      notifyListeners();
      return false;
    }
  }
  
  // Remove from wishlist
  Future<bool> removeFromWishlist(String productId) async {
    _errorMessage = null;
    
    try {
      _wishlist.removeWhere((product) => product.id == productId);
      await _saveWishlistToPreferences();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'فشل إزالة المنتج من المفضلة';
      notifyListeners();
      return false;
    }
  }
  
  // Toggle wishlist
  Future<bool> toggleWishlist(String productId) async {
    if (_wishlist.any((p) => p.id == productId)) {
      return removeFromWishlist(productId);
    } else {
      return addToWishlist(productId);
    }
  }
  
  // Check if product is in wishlist
  bool isInWishlist(String productId) {
    return _wishlist.any((product) => product.id == productId);
  }
  
  // Get cart item quantity
  int getCartItemQuantity(String productId) {
    final item = _cartItems.firstWhere(
      (item) => (item).productId == productId,
      orElse: () => CartItem(id: '', productId: '', name: '', price: 0.0, quantity: 0, image: '', addedAt: DateTime.now()),
    );
    return item.quantity;
  }
  
  // Set filters
  void setCategoryFilter(String category) {
    _selectedCategory = category;
    _applyFiltersAndSorting();
    notifyListeners();
  }
  
  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    _applyFiltersAndSorting();
    notifyListeners();
  }
  
  void setSortBy(String sortBy, {bool ascending = true}) {
    _sortBy = sortBy;
    _sortAscending = ascending;
    _applyFiltersAndSorting();
    notifyListeners();
  }
  
  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFiltersAndSorting();
    notifyListeners();
  }
  
  // Apply filters and sorting
  void _applyFiltersAndSorting() {
    var filteredProducts = List<Product>.from(_products);
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filteredProducts = filteredProducts.where((product) =>
          product.name.toLowerCase().contains(_searchQuery) ||
          product.description.toLowerCase().contains(_searchQuery) ||
          product.category.toLowerCase().contains(_searchQuery)
      ).toList();
    }
    
    // Apply category filter
    if (_selectedCategory != 'all') {
      filteredProducts = filteredProducts
          .where((product) => product.category == _selectedCategory)
          .toList();
    }
    
    // Apply price filter
    filteredProducts = filteredProducts.where((product) =>
        product.price >= _minPrice && product.price <= _maxPrice
    ).toList();
    
    // Apply sorting
    filteredProducts.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case 'name':
          comparison = a.name.compareTo(b.name);
          break;
        case 'price':
          comparison = a.price.compareTo(b.price);
          break;
        case 'rating':
          comparison = a.rating.compareTo(b.rating);
          break;
        case 'date':
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
      }
      
      return _sortAscending ? comparison : -comparison;
    });
    
    _products = filteredProducts;
  }
  
  // Get categories
  List<String> getCategories() {
    final categories = _products.map((product) => product.category).toSet().toList();
    categories.sort();
    return ['all', ...categories];
  }
  
  // Get featured products
  List<Product> getFeaturedProducts({int limit = 10}) {
    return _products.where((product) => product.isFeatured).take(limit).toList();
  }
  
  // Get products on sale
  List<Product> getProductsOnSale({int limit = 10}) {
    return _products.where((product) => product.discountPercentage > 0).take(limit).toList();
  }
  
  // Get top rated products
  List<Product> getTopRatedProducts({int limit = 10}) {
    final sortedProducts = List<Product>.from(_products);
    sortedProducts.sort((a, b) => b.rating.compareTo(a.rating));
    return sortedProducts.take(limit).toList();
  }
  
  // Checkout
  Future<Map<String, dynamic>> checkout(Map<String, dynamic> checkoutData) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _storeService.checkout(checkoutData);
      
      if (response['success']) {
        // Clear cart after successful checkout
        await clearCart();
        return response;
      } else {
        _errorMessage = response['message'] ?? 'فشل إتمام الطلب';
        notifyListeners();
        return response;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء إتمام الطلب';
      notifyListeners();
      return {'success': false, 'message': _errorMessage};
    } finally {
      _setLoading(false);
    }
  }
  
  // Load saved data
  Future<void> loadSavedData() async {
    await Future.wait([
      _loadCartFromPreferences(),
      _loadWishlistFromPreferences(),
    ]);
  }
  
  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  Future<void> _saveCartToPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = _cartItems.map((item) => (item).toJson()).toList();
    await prefs.setString('cart', cartJson.toString());
  }
  
  Future<void> _loadCartFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartString = prefs.getString('cart');
      if (cartString != null) {
        final List<dynamic> cartJson = json.decode(cartString);
        _cartItems = cartJson.map((json) => CartItem.fromJson(json as Map<String, dynamic>)).toList();
        notifyListeners();
      }
    } catch (e) {
      // Handle error silently
    }
  }
  
  Future<void> _saveWishlistToPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final wishlistIds = _wishlist.map((product) => product.id).toList();
    await prefs.setStringList('wishlist', wishlistIds);
  }
  
  Future<void> _loadWishlistFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wishlistIds = prefs.getStringList('wishlist');
      if (wishlistIds != null) {
        _wishlist = _products.where((product) => wishlistIds.contains(product.id)).toList();
        notifyListeners();
      }
    } catch (e) {
      // Handle error silently
    }
  }
  
  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  // Reset filters
  void resetFilters() {
    _selectedCategory = 'all';
    _minPrice = 0.0;
    _maxPrice = 10000.0;
    _sortBy = 'name';
    _sortAscending = true;
    _searchQuery = '';
    _applyFiltersAndSorting();
    notifyListeners();
  }
  
  // Clear data
  void clearData() {
    _products.clear();
    _cartItems.clear();
    _wishlist.clear();
    _lastUpdated = null;
    _errorMessage = null;
    notifyListeners();
  }
}
