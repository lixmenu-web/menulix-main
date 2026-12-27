/// Placeholder HTTP service for communicating with the existing Next.js APIs.
///
/// Phase 01 intentionally does not perform network requests.
/// In Phase 02, configure HTTPS base URL and a persistent cookie jar here
/// (`admin_session` httpOnly cookie per Technical_Handover_Report.pdf Section 8).
class ApiService {
  ApiService({this.baseUrl = ''});

  final String baseUrl;

  bool get isConfigured => baseUrl.isNotEmpty;
}
