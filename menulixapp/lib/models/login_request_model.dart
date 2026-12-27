/// Request payload for `POST /api/admin/login`.
/// Contract reference: Technical_Handover_Report.pdf — Section 7.3.
class LoginRequestModel {
  const LoginRequestModel({
    required this.slug,
    required this.pin,
  });

  final String slug;
  final String pin;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'slug': slug,
      'pin': pin,
    };
  }
}
