class MenuItemModel {
  final int id;
  final int restaurantId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final String itemType; // VEG, NON_VEG, VEGAN
  final bool isAvailable;
  final bool isFeatured;
  final double rating;

  const MenuItemModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    required this.itemType,
    required this.isAvailable,
    required this.isFeatured,
    required this.rating,
  });

  bool get isVeg => itemType == 'VEG' || itemType == 'VEGAN';

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'],
      restaurantId: json['restaurant']?['id'] ?? 0,
      name: json['name'],
      description: json['description'],
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'],
      itemType: json['itemType'] ?? 'VEG',
      isAvailable: json['available'] ?? json['isAvailable'] ?? true,
      isFeatured: json['featured'] ?? json['isFeatured'] ?? false,
      rating: (json['rating'] ?? 0).toDouble(),
    );
  }
}
