/// Cuisine model — used by the cuisine-filter chip row on the dashboard.
/// The backend may serve these from GET /api/cuisines or as embedded data.
class CuisineModel {
  final int id;
  final String name;
  final String? imageUrl;

  const CuisineModel({
    required this.id,
    required this.name,
    this.imageUrl,
  });

  factory CuisineModel.fromJson(Map<String, dynamic> json) {
    return CuisineModel(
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is CuisineModel && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
