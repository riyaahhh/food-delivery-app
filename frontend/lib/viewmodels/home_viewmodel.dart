import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/restaurant_model.dart';

class HomeViewModel extends ChangeNotifier {
  // ─── State ──────────────────────────────────────────────────
  List<RestaurantModel> _allRestaurants = [];
  List<RestaurantModel> _filteredRestaurants = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  bool _isFilterLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  int? _selectedCategoryId;
  String? _selectedCuisine;

  // ─── Getters ────────────────────────────────────────────────
  List<RestaurantModel> get restaurants => _filteredRestaurants;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isFilterLoading => _isFilterLoading;
  bool get isError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCuisine => _selectedCuisine;

  /// Hard-coded cuisine chips shown in the dashboard filter row.
  /// These are also supplemented from the API if available.
  static const List<String> defaultCuisines = [
    'All',
    'Indian',
    'Chinese',
    'Italian',
    'Fast Food',
    'Desserts',
  ];

  // Demo offer banners
  final List<Map<String, String>> offerBanners = [
    {
      'title': '50% OFF up to ₹100',
      'subtitle': 'Use code FIRST50',
      'color': '#FF6B35',
      'imageUrl':
          'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=600',
    },
    {
      'title': 'Free Delivery All Day',
      'subtitle': 'On orders above ₹199',
      'color': '#1A1A2E',
      'imageUrl':
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600',
    },
    {
      'title': 'New Restaurant Alert!',
      'subtitle': 'Try something new today',
      'color': '#22C55E',
      'imageUrl':
          'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
    },
  ];

  // ─── Load everything ────────────────────────────────────────
  Future<void> loadData({String? city}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.wait([
        _loadRestaurants(city: city),
        _loadCategories(),
      ]);
    } catch (e) {
      _errorMessage = _friendlyError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retryLoad({String? city = 'Mumbai'}) => loadData(city: city);

  // ─── Private loaders ────────────────────────────────────────
  Future<void> _loadRestaurants({String? city, String? cuisine}) async {
    final query = StringBuffer(AppConstants.restaurants);
    final params = <String>[];
    if (city != null) params.add('city=${Uri.encodeComponent(city)}');
    if (cuisine != null) params.add('cuisine=${Uri.encodeComponent(cuisine)}');
    if (params.isNotEmpty) query.write('?${params.join('&')}');

    final data = await ApiService.getList(query.toString());
    _allRestaurants = data
        .whereType<Map<String, dynamic>>()
        .map((r) => RestaurantModel.fromJson(r))
        .toList();
    _selectedCuisine = cuisine;
    _applyFilter();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await ApiService.getList(AppConstants.categories);
      _categories = data
          .whereType<Map<String, dynamic>>()
          .map((c) => CategoryModel.fromJson(c))
          .toList();
    } catch (_) {
      // Categories failing shouldn't block the whole screen
      _categories = [];
    }
  }

  // ─── Cuisine filter ─────────────────────────────────────────
  Future<void> filterByCuisine(String? cuisine,
      {String city = 'Mumbai'}) async {
    _isFilterLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _loadRestaurants(
        city: city,
        cuisine: cuisine,
      );
    } catch (e) {
      _errorMessage = _friendlyError(e);
    } finally {
      _isFilterLoading = false;
      notifyListeners();
    }
  }

  // ─── Search / category filter ────────────────────────────────
  void search(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  void filterByCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    var result = _allRestaurants;
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((r) =>
              r.name.toLowerCase().contains(q) ||
              r.categories.any((c) => c.name.toLowerCase().contains(q)))
          .toList();
    }
    if (_selectedCategoryId != null) {
      result = result
          .where((r) => r.categories.any((c) => c.id == _selectedCategoryId))
          .toList();
    }
    _filteredRestaurants = result;
  }

  // ─── Derived ────────────────────────────────────────────────
  List<RestaurantModel> get topRated {
    final sorted = [..._allRestaurants]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(5).toList();
  }

  // ─── Helpers ────────────────────────────────────────────────
  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('socketexception') ||
        msg.contains('connection refused') ||
        msg.contains('network')) {
      return 'No internet connection. Please check your network.';
    }
    if (msg.contains('timeout')) {
      return 'Request timed out. The server may be busy.';
    }
    if (msg.contains('401') || msg.contains('unauthorized')) {
      return 'Session expired. Please log in again.';
    }
    return 'Failed to load restaurants. Tap retry to try again.';
  }
}
