/// Response payload for `POST /api/admin/login`.
/// Contract reference: Technical_Handover_Report.pdf — Section 7.3.
class LoginResponseModel {
  const LoginResponseModel({
    required this.success,
    required this.adminId,
    required this.restaurantId,
    required this.slug,
  });

  final bool success;
  final String adminId;
  final String restaurantId;
  final String slug;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      success: json['success'] as bool? ?? false,
      adminId: json['adminId'] as String? ?? '',
      restaurantId: json['restaurantId'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
    );
  }
}
