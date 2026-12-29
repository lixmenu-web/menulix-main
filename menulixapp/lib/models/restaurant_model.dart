/// Restaurant branding summary returned by `GET /api/{slug}/admin/bootstrap`
/// and `GET /api/admin/settings`.
class RestaurantModel {
  const RestaurantModel({
    required this.id,
    required this.slug,
    required this.nameEn,
    this.logoUrl,
    this.phoneNumber,
  });

  final String id;
  final String slug;
  final String nameEn;
  final String? logoUrl;
  final String? phoneNumber;

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final slug = json['slug'] as String? ?? '';
    final nameEn = json['nameEn'] as String? ??
        json['name'] as String? ??
        slug;

    return RestaurantModel(
      id: id,
      slug: slug,
      nameEn: nameEn,
      logoUrl: json['logoUrl'] as String? ?? json['logoR2Url'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
    );
  }
}
