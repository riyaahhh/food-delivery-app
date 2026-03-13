import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/order_model.dart';

class ProfileViewModel extends ChangeNotifier {
  Map<String, dynamic>? _profile;
  List<AddressModel> _addresses = [];
  bool _isLoading = false;

  Map<String, dynamic>? get profile => _profile;
  List<AddressModel> get addresses => _addresses;
  bool get isLoading => _isLoading;
  String get name => _profile?['name'] ?? '';
  String get email => _profile?['email'] ?? '';
  String get phone => _profile?['phone'] ?? '';

  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();
    try {
      final [profileData, addressData] = await Future.wait([
        ApiService.get(AppConstants.userProfile),
        ApiService.get(AppConstants.addresses),
      ]);
      _profile = profileData as Map<String, dynamic>;
      _addresses = (addressData as List)
          .map((a) => AddressModel.fromJson(a))
          .toList();
    } catch (e) {
      debugPrint('Profile load error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(String name, String phone) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await ApiService.patch(AppConstants.userProfile, {
        'name': name,
        'phone': phone,
      });
      _profile = data as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Update error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addAddress(AddressModel address) async {
    try {
      final data = await ApiService.post(
        AppConstants.addresses,
        address.toJson(),
      );
      _addresses.add(AddressModel.fromJson(data));
      notifyListeners();
    } catch (e) {
      debugPrint('Add address error: $e');
    }
  }

  Future<void> deleteAddress(int addressId) async {
    try {
      await ApiService.delete('${AppConstants.addresses}/$addressId');
      _addresses.removeWhere((a) => a.id == addressId);
      notifyListeners();
    } catch (e) {
      debugPrint('Delete address error: $e');
    }
  }
}
