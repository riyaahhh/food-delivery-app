import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/restaurant_model.dart';
import '../../data/models/menu_item_model.dart';

class RestaurantViewModel extends ChangeNotifier {
  RestaurantModel? _restaurant;
  List<MenuItemModel> _menuItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  RestaurantModel? get restaurant => _restaurant;
  List<MenuItemModel> get menuItems => _menuItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Group menu items by type
  List<MenuItemModel> get vegItems => _menuItems.where((m) => m.isVeg).toList();
  List<MenuItemModel> get nonVegItems =>
      _menuItems.where((m) => !m.isVeg).toList();

  Future<void> loadRestaurant(int restaurantId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final [restaurantData, menuData] = await Future.wait([
        ApiService.get('${AppConstants.restaurants}/$restaurantId'),
        ApiService.get('${AppConstants.restaurants}/$restaurantId/menu'),
      ]);
      _restaurant = RestaurantModel.fromJson(restaurantData);
      _menuItems = (menuData as List)
          .map((m) => MenuItemModel.fromJson(m))
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _restaurant = null;
    _menuItems = [];
  }
}
