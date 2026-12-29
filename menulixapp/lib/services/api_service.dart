import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../localizations/app_strings.dart';
import '../theme/app_constants.dart';
import 'api_config.dart';

/// Structured exception raised by [ApiService] for HTTP and network failures.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.isTimeout = false,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final String? errorCode;
  final bool isTimeout;
  final bool isNetworkError;

  bool get isUnauthenticated => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isUnauthorized => statusCode == 401 || statusCode == 403;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, errorCode: $errorCode, message: $message)';
}

/// Reusable HTTPS client using Firebase ID tokens (`Authorization: Bearer`).
///
/// Never logs ID tokens or user credentials.
class ApiService {
  ApiService({
    required this.config,
    http.Client? client,
    this.timeout = AppConstants.apiTimeout,
  }) : _client = client ?? http.Client();

  final ApiConfig config;
  final http.Client _client;
  final Duration timeout;

  /// Supplies the current Firebase ID token (optionally force-refreshed).
  Future<String?> Function({bool forceRefresh})? tokenProvider;

  /// Invoked when a protected request returns HTTP 401 or 403.
  Future<void> Function(int statusCode, String? errorCode, String path)?
      onUnauthorized;

  bool get isConfigured => config.baseUrl.isNotEmpty;

  /// Performs an authenticated GET request and decodes the JSON object response.
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
    String? bearerToken,
    bool notifyUnauthorized = true,
  }) async {
    final uri = config.buildUri(path, queryParameters: queryParameters);
    final headers = await _buildHeaders(bearerToken: bearerToken);

    final response = await _send(() => _client.get(uri, headers: headers));
    return _handleJsonResponse(
      response,
      path: path,
      notifyUnauthorized: notifyUnauthorized,
    );
  }

  /// Performs an authenticated POST request with an optional JSON body.
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    String? bearerToken,
    bool notifyUnauthorized = true,
  }) async {
    final uri = config.buildUri(path);
    final headers = await _buildHeaders(
      includeJsonContentType: true,
      bearerToken: bearerToken,
    );

    final response = await _send(
      () => _client.post(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
    return _handleJsonResponse(
      response,
      path: path,
      notifyUnauthorized: notifyUnauthorized,
    );
  }

  /// Performs an authenticated PUT request with an optional JSON body.
  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, dynamic>? body,
    String? bearerToken,
    bool notifyUnauthorized = true,
  }) async {
    final uri = config.buildUri(path);
    final headers = await _buildHeaders(
      includeJsonContentType: true,
      bearerToken: bearerToken,
    );

    final response = await _send(
      () => _client.put(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
    return _handleJsonResponse(
      response,
      path: path,
      notifyUnauthorized: notifyUnauthorized,
    );
  }

  Future<Map<String, String>> _buildHeaders({
    bool includeJsonContentType = false,
    String? bearerToken,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }

    final resolvedToken =
        bearerToken ?? (tokenProvider != null ? await tokenProvider!() : null);
    if (resolvedToken != null && resolvedToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $resolvedToken';
    }
    return headers;
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        message: AppStrings.requestTimeoutError,
        isTimeout: true,
      );
    } on SocketException {
      throw const ApiException(
        message: AppStrings.networkUnavailableError,
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        message: AppStrings.networkUnavailableError,
        isNetworkError: true,
      );
    }
  }

  Future<Map<String, dynamic>> _handleJsonResponse(
    http.Response response, {
    required String path,
    required bool notifyUnauthorized,
  }) async {
    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      final decoded = _tryDecodeObject(response.body);
      if (decoded == null) {
        throw ApiException(
          message: AppStrings.invalidResponseError,
          statusCode: status,
        );
      }
      return decoded;
    }

    final decodedError = _tryDecodeObject(response.body);
    final errorCode = decodedError?['error'] as String?;

    if ((status == 401 || status == 403) && notifyUnauthorized) {
      final callback = onUnauthorized;
      if (callback != null) {
        await callback(status, errorCode, path);
      }
    }

    throw ApiException(
      statusCode: status,
      errorCode: errorCode,
      message: _mapErrorMessage(status, errorCode),
    );
  }

  Map<String, dynamic>? _tryDecodeObject(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String _mapErrorMessage(int statusCode, String? errorCode) {
    switch (errorCode) {
      case 'EMAIL_NOT_VERIFIED':
        return AppStrings.emailNotVerifiedMessage;
      case 'ADMIN_NOT_AUTHORIZED':
        return AppStrings.adminNotAuthorizedError;
      case 'SESSION_RESTAURANT_MISMATCH':
        return AppStrings.sessionMismatchError;
      case 'RESTAURANT_ALREADY_REGISTERED':
        return AppStrings.restaurantSavedMessage;
      case 'SESSION_EXPIRED':
      case 'INVALID_TOKEN':
      case 'UNAUTHORIZED':
        return AppStrings.sessionExpiredMessage;
    }

    switch (statusCode) {
      case 401:
        return AppStrings.sessionExpiredMessage;
      case 403:
        return AppStrings.adminNotAuthorizedError;
      case 429:
        return AppStrings.tooManyRequestsError;
      default:
        return AppStrings.serverError;
    }
  }

  void dispose() {
    _client.close();
  }
}
