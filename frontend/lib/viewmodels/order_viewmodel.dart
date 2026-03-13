import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/order_model.dart';

class OrderViewModel extends ChangeNotifier {
  List<OrderModel> _orders = [];
  OrderModel? _currentOrder;
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  OrderModel? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<OrderModel?> placeOrder({
    required int deliveryAddressId,
    required String paymentMethod,
    String? couponCode,
    String? specialInstructions,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await ApiService.post(AppConstants.orders, {
        'deliveryAddressId': deliveryAddressId,
        'paymentMethod': paymentMethod,
        if (couponCode != null && couponCode.isNotEmpty)
          'couponCode': couponCode,
        if (specialInstructions != null)
          'specialInstructions': specialInstructions,
      });
      _currentOrder = OrderModel.fromJson(data);
      _orders.insert(0, _currentOrder!);
      return _currentOrder;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await ApiService.get(AppConstants.orders) as List;
      _orders = data.map((o) => OrderModel.fromJson(o)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OrderModel?> getOrderById(int orderId) async {
    try {
      final data = await ApiService.get('${AppConstants.orders}/$orderId');
      _currentOrder = OrderModel.fromJson(data);
      notifyListeners();
      return _currentOrder;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }
}
