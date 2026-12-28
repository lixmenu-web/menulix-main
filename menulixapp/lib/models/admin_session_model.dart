/// Verified restaurant admin session returned by `GET /api/admin/check-session`.
class AdminSessionModel {
  const AdminSessionModel({
    required this.authenticated,
    required this.restaurantId,
    required this.restaurantSlug,
    required this.adminUserId,
    required this.firebaseUid,
    required this.emailVerified,
    this.email,
  });

  final bool authenticated;
  final String restaurantId;
  final String restaurantSlug;
  final String adminUserId;
  final String firebaseUid;
  final String? email;
  final bool emailVerified;

  factory AdminSessionModel.fromJson(Map<String, dynamic> json) {
    final authenticated = json['authenticated'] as bool? ?? false;
    final restaurantId = json['restaurantId'] as String? ?? '';
    final restaurantSlug = json['restaurantSlug'] as String? ?? '';
    final adminUserId = json['adminUserId'] as String? ?? '';
    final firebaseUid = json['firebaseUid'] as String? ?? '';
    final emailVerified = json['emailVerified'] as bool? ?? false;

    if (!authenticated ||
        restaurantId.isEmpty ||
        restaurantSlug.isEmpty ||
        adminUserId.isEmpty ||
        firebaseUid.isEmpty) {
      throw const FormatException('Invalid admin session response.');
    }

    return AdminSessionModel(
      authenticated: authenticated,
      restaurantId: restaurantId,
      restaurantSlug: restaurantSlug,
      adminUserId: adminUserId,
      firebaseUid: firebaseUid,
      email: json['email'] as String?,
      emailVerified: emailVerified,
    );
  }
}
