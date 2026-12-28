/// Response payload for `POST /api/admin/login`.
/// Matches the live Next.js backend (`apps/backend/app/api/admin/login/route.ts`).
class LoginResponseModel {
  const LoginResponseModel({
    required this.ok,
    required this.adminUserId,
    required this.restaurantId,
    required this.restaurantSlug,
  });

  final bool ok;
  final String adminUserId;
  final String restaurantId;
  final String restaurantSlug;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final ok = json['ok'] as bool? ?? false;
    final adminUserId = json['adminUserId'] as String? ?? '';
    final restaurantId = json['restaurantId'] as String? ?? '';
    final restaurantSlug = json['restaurantSlug'] as String? ?? '';

    if (!ok ||
        adminUserId.isEmpty ||
        restaurantId.isEmpty ||
        restaurantSlug.isEmpty) {
      throw const FormatException('Invalid login response.');
    }

    return LoginResponseModel(
      ok: ok,
      adminUserId: adminUserId,
      restaurantId: restaurantId,
      restaurantSlug: restaurantSlug,
    );
  }
}
