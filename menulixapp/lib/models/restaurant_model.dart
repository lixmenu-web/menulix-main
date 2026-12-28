/// Restaurant branding summary returned by `GET /api/{slug}/admin/bootstrap`.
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
    );
  }
}
