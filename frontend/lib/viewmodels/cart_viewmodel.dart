import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/cart_model.dart';

class CartViewModel extends ChangeNotifier {
  CartModel? _cart;
  bool _isLoading = false;
  String? _errorMessage;
  String? _appliedCoupon;
  double _discountAmount = 0;

  CartModel? get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get appliedCoupon => _appliedCoupon;

  double get subtotal => _cart?.subtotal ?? 0;
  double get gstAmount => subtotal * AppConstants.gstRate;
  double get deliveryCharge => (subtotal > 0) ? 30.0 : 0.0;
  double get discountAmount => _discountAmount;
  double get grandTotal =>
      subtotal + gstAmount + deliveryCharge - _discountAmount;
  int get itemCount => _cart?.totalItems ?? 0;

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await ApiService.get(AppConstants.cart);
      _cart = CartModel.fromJson(data);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(int menuItemId, {int quantity = 1}) async {
    try {
      final data = await ApiService.post(AppConstants.cartItems, {
        'menuItemId': menuItemId,
        'quantity': quantity,
      });
      _cart = CartModel.fromJson(data);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateQuantity(int menuItemId, int quantity) async {
    try {
      final data = await ApiService.put(
        '${AppConstants.cartItems}/$menuItemId',
        {'quantity': quantity},
      );
      _cart = CartModel.fromJson(data);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> removeItem(int menuItemId) async {
    try {
      final data = await ApiService.delete(
        '${AppConstants.cartItems}/$menuItemId',
      );
      _cart = CartModel.fromJson(data);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    try {
      await ApiService.delete(AppConstants.cart);
      _cart = null;
      _appliedCoupon = null;
      _discountAmount = 0;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Simple client-side coupon validation (real validation happens server-side on order)
  void applyCoupon(String code) {
    // Will be applied during place order via API
    _appliedCoupon = code.trim().toUpperCase();
    notifyListeners();
  }

  void removeCoupon() {
    _appliedCoupon = null;
    _discountAmount = 0;
    notifyListeners();
  }

  bool get hasItems => (_cart?.cartItems.isNotEmpty) ?? false;
}
