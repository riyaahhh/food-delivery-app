class OrderModel {
  final int id;
  final String orderNumber;
  final String status;
  final double subtotal;
  final double gstAmount;
  final double deliveryCharge;
  final double discountAmount;
  final double grandTotal;
  final String paymentMethod;
  final String? couponCode;
  final String? specialInstructions;
  final String? estimatedDelivery;
  final String restaurantName;
  final List<OrderItemModel> orderItems;
  final AddressModel deliveryAddress;
  final String createdAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.subtotal,
    required this.gstAmount,
    required this.deliveryCharge,
    required this.discountAmount,
    required this.grandTotal,
    required this.paymentMethod,
    this.couponCode,
    this.specialInstructions,
    this.estimatedDelivery,
    required this.restaurantName,
    required this.orderItems,
    required this.deliveryAddress,
    required this.createdAt,
  });

  bool get isDelivered => status == 'DELIVERED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isActive => !isDelivered && !isCancelled;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderNumber: json['orderNumber'] ?? '',
      status: json['status'] ?? 'PLACED',
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      gstAmount: (json['gstAmount'] ?? 0).toDouble(),
      deliveryCharge: (json['deliveryCharge'] ?? 0).toDouble(),
      discountAmount: (json['discountAmount'] ?? 0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'CASH_ON_DELIVERY',
      couponCode: json['couponCode'],
      specialInstructions: json['specialInstructions'],
      estimatedDelivery: json['estimatedDelivery'],
      restaurantName: json['restaurant']?['name'] ?? '',
      orderItems:
          (json['orderItems'] as List<dynamic>?)
              ?.map((i) => OrderItemModel.fromJson(i))
              .toList() ??
          [],
      deliveryAddress: AddressModel.fromJson(json['deliveryAddress'] ?? {}),
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class OrderItemModel {
  final int id;
  final String name;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const OrderItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'],
      unitPrice: (json['unitPrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
    );
  }
}

class AddressModel {
  final int? id;
  final String label;
  final String addressLine;
  final String city;
  final String state;
  final String pincode;
  final bool isDefault;

  const AddressModel({
    this.id,
    required this.label,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.pincode,
    this.isDefault = false,
  });

  String get fullAddress => '$addressLine, $city - $pincode';

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'],
      label: json['label'] ?? 'Home',
      addressLine: json['addressLine'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      isDefault: json['default'] ?? json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'addressLine': addressLine,
    'city': city,
    'state': state,
    'pincode': pincode,
    'isDefault': isDefault,
  };
}
