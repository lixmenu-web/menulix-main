/// Basic restaurant metadata returned by `GET /data/restaurant?slug=`.
/// Used on the admin login screen to display restaurant branding (Phase 02).
class RestaurantModel {
  const RestaurantModel({
    required this.id,
    required this.slug,
    required this.nameEn,
    this.logoUrl,
  });

  final String id;
  final String slug;
  final String nameEn;
  final String? logoUrl;

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
    );
  }
}
