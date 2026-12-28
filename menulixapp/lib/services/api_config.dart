import '../theme/app_constants.dart';

/// Centralized API environment configuration.
///
/// Configure at build/run time using:
/// `flutter run --dart-define=MENULIX_API_BASE_URL=https://menulix.netlify.app`
class ApiConfig {
  ApiConfig({String? baseUrl})
      : baseUrl = _normalizeAndValidate(
          baseUrl ??
              const String.fromEnvironment(
                'MENULIX_API_BASE_URL',
                defaultValue: AppConstants.defaultApiBaseUrl,
              ),
        );

  /// Deployed Next.js backend base URL (origin only, no trailing slash).
  final String baseUrl;

  /// Separate deployed frontend origin (not used as the API base URL).
  static const String frontendUrl = AppConstants.frontendBaseUrl;

  Uri get baseUri => Uri.parse(baseUrl);

  /// Builds an absolute URI for an API [path] and optional [queryParameters].
  Uri buildUri(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  static String _normalizeAndValidate(String raw) {
    final trimmed = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      throw ArgumentError('API base URL cannot be empty.');
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw ArgumentError('Invalid API base URL: $trimmed');
    }

    final isLocalDevHost = uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '10.0.2.2';

    if (uri.scheme != 'https' && !(uri.scheme == 'http' && isLocalDevHost)) {
      throw ArgumentError(
        'Production API base URL must use HTTPS.',
      );
    }

    return trimmed;
  }
}
