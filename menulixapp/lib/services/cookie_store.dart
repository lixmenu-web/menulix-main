import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction over encrypted key-value storage so tests can run in memory.
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// OS-backed secure storage (Android Keystore / iOS Keychain).
class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Serializable representation of a cookie returned by the backend.
class StoredCookie {
  const StoredCookie({
    required this.name,
    required this.value,
    required this.host,
    this.path = '/',
    this.expiresAtUtc,
    this.secure = true,
    this.httpOnly = true,
  });

  final String name;
  final String value;
  final String host;
  final String path;
  final DateTime? expiresAtUtc;
  final bool secure;
  final bool httpOnly;

  bool isExpired(DateTime nowUtc) {
    if (value.isEmpty) return true;
    final expires = expiresAtUtc;
    if (expires == null) return false;
    return !expires.isAfter(nowUtc);
  }

  bool matchesUri(Uri uri) {
    if (uri.host.toLowerCase() != host.toLowerCase()) return false;
    if (secure && uri.scheme != 'https') return false;
    final targetPath = uri.path.isEmpty ? '/' : uri.path;
    return targetPath.startsWith(path);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'value': value,
      'host': host,
      'path': path,
      'expiresAtUtc': expiresAtUtc?.toIso8601String(),
      'secure': secure,
      'httpOnly': httpOnly,
    };
  }

  factory StoredCookie.fromJson(Map<String, dynamic> json) {
    final rawExpiry = json['expiresAtUtc'] as String?;
    return StoredCookie(
      name: json['name'] as String? ?? '',
      value: json['value'] as String? ?? '',
      host: json['host'] as String? ?? '',
      path: json['path'] as String? ?? '/',
      expiresAtUtc: rawExpiry != null ? DateTime.tryParse(rawExpiry)?.toUtc() : null,
      secure: json['secure'] as bool? ?? true,
      httpOnly: json['httpOnly'] as bool? ?? true,
    );
  }
}

/// Persistent secure cookie store scoped to backend hosts.
///
/// Never logs cookie values. Respects `Max-Age`, `Expires`, `Path`, and `Secure`.
class CookieStore {
  CookieStore({
    required KeyValueStore storage,
    DateTime Function()? clock,
  })  : _storage = storage,
        _clock = clock ?? (() => DateTime.now().toUtc());

  static const String _storageKey = 'menulix_session_cookies_v1';

  final KeyValueStore _storage;
  final DateTime Function() _clock;
  final Map<String, StoredCookie> _cookies = <String, StoredCookie>{};
  bool _loaded = false;

  String _cookieKey(String host, String name) =>
      '${host.toLowerCase()}::$name';

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;

    final raw = await _storage.read(_storageKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        await _storage.delete(_storageKey);
        return;
      }

      final now = _clock();
      var changed = false;
      for (final entry in decoded) {
        if (entry is! Map<String, dynamic>) continue;
        final cookie = StoredCookie.fromJson(entry);
        if (cookie.name.isEmpty || cookie.host.isEmpty) continue;
        if (cookie.isExpired(now)) {
          changed = true;
          continue;
        }
        _cookies[_cookieKey(cookie.host, cookie.name)] = cookie;
      }

      if (changed) {
        await _persist();
      }
    } catch (_) {
      await _storage.delete(_storageKey);
    }
  }

  Future<void> _persist() async {
    if (_cookies.isEmpty) {
      await _storage.delete(_storageKey);
      return;
    }
    final payload = _cookies.values.map((cookie) => cookie.toJson()).toList();
    await _storage.write(_storageKey, jsonEncode(payload));
  }

  /// Parses and stores cookies from a raw HTTP `Set-Cookie` header value.
  Future<void> saveFromSetCookieHeader(Uri requestUri, String? header) async {
    if (header == null || header.trim().isEmpty) return;
    await _ensureLoaded();

    final now = _clock();
    final parts = splitSetCookieHeader(header);
    var changed = false;

    for (final rawCookie in parts) {
      final cookie = _parseCookie(rawCookie, requestUri, now);
      if (cookie == null) continue;

      final key = _cookieKey(cookie.host, cookie.name);
      if (cookie.isExpired(now)) {
        if (_cookies.remove(key) != null) {
          changed = true;
        }
      } else {
        _cookies[key] = cookie;
        changed = true;
      }
    }

    if (changed) {
      await _persist();
    }
  }

  /// Builds the `Cookie` request header for [uri], pruning expired cookies.
  Future<String?> buildCookieHeader(Uri uri) async {
    await _ensureLoaded();

    final now = _clock();
    final expiredKeys = <String>[];
    final matching = <String>[];

    _cookies.forEach((key, cookie) {
      if (cookie.isExpired(now)) {
        expiredKeys.add(key);
        return;
      }
      if (cookie.matchesUri(uri)) {
        matching.add('${cookie.name}=${cookie.value}');
      }
    });

    if (expiredKeys.isNotEmpty) {
      for (final key in expiredKeys) {
        _cookies.remove(key);
      }
      await _persist();
    }

    if (matching.isEmpty) return null;
    return matching.join('; ');
  }

  /// Returns true if a non-expired cookie named [name] is stored for [uri].
  Future<bool> hasCookie(Uri uri, String name) async {
    await _ensureLoaded();
    final now = _clock();
    final key = _cookieKey(uri.host, name);
    final cookie = _cookies[key];
    if (cookie == null) return false;
    if (cookie.isExpired(now)) {
      _cookies.remove(key);
      await _persist();
      return false;
    }
    return cookie.matchesUri(uri);
  }

  /// Removes all stored cookies from memory and encrypted storage.
  Future<void> clearAll() async {
    _cookies.clear();
    _loaded = true;
    await _storage.delete(_storageKey);
  }

  /// Splits combined `Set-Cookie` header strings safely without breaking
  /// comma-containing `Expires=` dates (e.g. `Mon, 28 Dec 2026 07:00:00 GMT`).
  static List<String> splitSetCookieHeader(String header) {
    final result = <String>[];
    final buffer = StringBuffer();
    var inExpires = false;

    for (var i = 0; i < header.length; i++) {
      final char = header[i];
      if (char == ',') {
        if (inExpires) {
          buffer.write(char);
          inExpires = false;
        } else {
          final current = buffer.toString().trim();
          if (current.isNotEmpty) result.add(current);
          buffer.clear();
        }
      } else {
        buffer.write(char);
        final lowerTail = buffer.toString().toLowerCase();
        if (lowerTail.endsWith('expires=')) {
          inExpires = true;
        }
      }
    }

    final remaining = buffer.toString().trim();
    if (remaining.isNotEmpty) result.add(remaining);
    return result;
  }

  StoredCookie? _parseCookie(String raw, Uri requestUri, DateTime nowUtc) {
    final segments = raw.split(';');
    if (segments.isEmpty) return null;

    final nameValue = segments.first.trim();
    final separator = nameValue.indexOf('=');
    if (separator <= 0) return null;

    final name = nameValue.substring(0, separator).trim();
    final value = nameValue.substring(separator + 1).trim();
    if (name.isEmpty) return null;

    var path = '/';
    var secure = false;
    var httpOnly = false;
    DateTime? expiresAtUtc;

    for (var i = 1; i < segments.length; i++) {
      final attr = segments[i].trim();
      if (attr.isEmpty) continue;
      final eq = attr.indexOf('=');
      final attrName = (eq >= 0 ? attr.substring(0, eq) : attr).trim().toLowerCase();
      final attrValue = eq >= 0 ? attr.substring(eq + 1).trim() : '';

      switch (attrName) {
        case 'path':
          if (attrValue.isNotEmpty) path = attrValue;
          break;
        case 'secure':
          secure = true;
          break;
        case 'httponly':
          httpOnly = true;
          break;
        case 'max-age':
          final seconds = int.tryParse(attrValue);
          if (seconds != null) {
            expiresAtUtc = seconds <= 0
                ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
                : nowUtc.add(Duration(seconds: seconds));
          }
          break;
        case 'expires':
          if (expiresAtUtc == null && attrValue.isNotEmpty) {
            try {
              expiresAtUtc = HttpDate.parse(attrValue).toUtc();
            } catch (_) {
              // Ignore unparseable Expires date and rely on Max-Age if present.
            }
          }
          break;
      }
    }

    return StoredCookie(
      name: name,
      value: value,
      host: requestUri.host,
      path: path,
      expiresAtUtc: expiresAtUtc,
      secure: secure,
      httpOnly: httpOnly,
    );
  }
}
