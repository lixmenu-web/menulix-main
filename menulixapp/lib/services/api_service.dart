import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../localizations/app_strings.dart';
import '../theme/app_constants.dart';
import 'api_config.dart';
import 'cookie_store.dart';

/// Structured exception raised by [ApiService] for HTTP and network failures.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.isTimeout = false,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final bool isTimeout;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}

/// Reusable HTTPS client with persistent secure cookie handling.
///
/// Never logs PINs or cookie values.
class ApiService {
  ApiService({
    required this.config,
    required this.cookieStore,
    http.Client? client,
    this.timeout = AppConstants.apiTimeout,
  }) : _client = client ?? http.Client();

  final ApiConfig config;
  final CookieStore cookieStore;
  final http.Client _client;
  final Duration timeout;

  /// Invoked when a protected request returns HTTP 401 or 403.
  Future<void> Function(int statusCode, String path)? onUnauthorized;

  bool get isConfigured => config.baseUrl.isNotEmpty;

  /// Performs a GET request and decodes the JSON object response.
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
    bool notifyUnauthorized = true,
  }) async {
    final uri = config.buildUri(path, queryParameters: queryParameters);
    final headers = await _buildHeaders(uri);

    final response = await _send(
      () => _client.get(uri, headers: headers),
    );
    await _captureCookies(uri, response);
    return _handleJsonResponse(
      response,
      path: path,
      notifyUnauthorized: notifyUnauthorized,
    );
  }

  /// Performs a POST request with an optional JSON body.
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    bool notifyUnauthorized = true,
  }) async {
    final uri = config.buildUri(path);
    final headers = await _buildHeaders(uri, includeJsonContentType: true);

    final response = await _send(
      () => _client.post(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
    await _captureCookies(uri, response);
    return _handleJsonResponse(
      response,
      path: path,
      notifyUnauthorized: notifyUnauthorized,
    );
  }

  Future<bool> hasSessionCookie() {
    return cookieStore.hasCookie(
      config.baseUri,
      AppConstants.adminSessionCookieName,
    );
  }

  Future<void> clearSessionCookies() => cookieStore.clearAll();

  Future<Map<String, String>> _buildHeaders(
    Uri uri, {
    bool includeJsonContentType = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }

    final cookieHeader = await cookieStore.buildCookieHeader(uri);
    if (cookieHeader != null) {
      headers['Cookie'] = cookieHeader;
    }
    return headers;
  }

  Future<void> _captureCookies(Uri uri, http.Response response) async {
    String? setCookie;
    response.headers.forEach((key, value) {
      if (key.toLowerCase() == 'set-cookie') {
        setCookie = value;
      }
    });
    if (setCookie != null) {
      await cookieStore.saveFromSetCookieHeader(uri, setCookie);
    }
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

    if ((status == 401 || status == 403) && notifyUnauthorized) {
      final callback = onUnauthorized;
      if (callback != null) {
        await callback(status, path);
      }
    }

    final decodedError = _tryDecodeObject(response.body);
    final serverMessage = decodedError?['error'] as String?;

    throw ApiException(
      statusCode: status,
      message: _mapErrorMessage(status, serverMessage),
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

  String _mapErrorMessage(int statusCode, String? serverMessage) {
    switch (statusCode) {
      case 400:
        return serverMessage?.isNotEmpty == true
            ? serverMessage!
            : AppStrings.badRequestError;
      case 401:
        return AppStrings.invalidPinError;
      case 403:
        return AppStrings.sessionMismatchError;
      case 404:
        return AppStrings.notFoundError;
      case 429:
        return AppStrings.tooManyAttemptsError;
      default:
        if (statusCode >= 500) {
          return AppStrings.serverError;
        }
        return serverMessage?.isNotEmpty == true
            ? serverMessage!
            : AppStrings.serverError;
    }
  }

  void dispose() {
    _client.close();
  }
}
