import 'menu_item_model.dart';

class CartModel {
  final int id;
  final List<CartItemModel> cartItems;
  final int? restaurantId;
  final String? restaurantName;

  const CartModel({
    required this.id,
    required this.cartItems,
    this.restaurantId,
    this.restaurantName,
  });

  double get subtotal =>
      cartItems.fold(0, (sum, item) => sum + (item.unitPrice * item.quantity));

  int get totalItems => cartItems.fold(0, (sum, item) => sum + item.quantity);

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'],
      cartItems:
          (json['cartItems'] as List<dynamic>?)
              ?.map((i) => CartItemModel.fromJson(i))
              .toList() ??
          [],
      restaurantId: json['restaurant']?['id'],
      restaurantName: json['restaurant']?['name'],
    );
  }
}

class CartItemModel {
  final int id;
  final MenuItemModel menuItem;
  int quantity;
  final double unitPrice;

  CartItemModel({
    required this.id,
    required this.menuItem,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalPrice => unitPrice * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'],
      menuItem: MenuItemModel.fromJson(json['menuItem']),
      quantity: json['quantity'],
      unitPrice: (json['unitPrice'] ?? 0).toDouble(),
    );
  }
}
