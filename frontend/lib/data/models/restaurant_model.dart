class RestaurantModel {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? coverImageUrl;
  final String city;
  final String addressLine;
  final double rating;
  final int totalRatings;
  final int avgDeliveryTime;
  final double deliveryCharge;
  final double minOrderAmount;
  final bool isVegOnly;
  final bool isActive;
  final List<CategoryModel> categories;

  const RestaurantModel({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.coverImageUrl,
    required this.city,
    required this.addressLine,
    required this.rating,
    required this.totalRatings,
    required this.avgDeliveryTime,
    required this.deliveryCharge,
    required this.minOrderAmount,
    required this.isVegOnly,
    required this.isActive,
    required this.categories,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Unknown Restaurant',
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      city: (json['city'] as String?) ?? '',
      addressLine: (json['addressLine'] as String?) ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: (json['totalRatings'] as num?)?.toInt() ?? 0,
      avgDeliveryTime: (json['avgDeliveryTime'] as num?)?.toInt() ?? 30,
      deliveryCharge: (json['deliveryCharge'] as num?)?.toDouble() ?? 30.0,
      minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble() ?? 0.0,
      isVegOnly:
          (json['vegOnly'] as bool?) ?? (json['isVegOnly'] as bool?) ?? false,
      isActive:
          (json['active'] as bool?) ?? (json['isActive'] as bool?) ?? true,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((c) => CategoryModel.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'imageUrl': imageUrl,
        'coverImageUrl': coverImageUrl,
        'city': city,
        'addressLine': addressLine,
        'rating': rating,
        'totalRatings': totalRatings,
        'avgDeliveryTime': avgDeliveryTime,
        'deliveryCharge': deliveryCharge,
        'minOrderAmount': minOrderAmount,
        'isVegOnly': isVegOnly,
        'isActive': isActive,
        'categories': categories.map((c) => c.toJson()).toList(),
      };
}

class CategoryModel {
  final int id;
  final String name;
  final String? imageUrl;

  const CategoryModel({required this.id, required this.name, this.imageUrl});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (imageUrl != null) 'imageUrl': imageUrl,
      };
}
