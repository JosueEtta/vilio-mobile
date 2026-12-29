import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'auth_repository.dart';

/// Connects the authentication screens to the Vilio REST API.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({
    required String apiBaseUrl,
    http.Client? client,
    FlutterSecureStorage? storage,
  }) : _client = client ?? http.Client(),
       _storage = storage ?? const FlutterSecureStorage(),
       _baseUri = _normaliseBaseUri(apiBaseUrl);

  static const _accessTokenKey = 'vilio_access_token';
  static const _refreshTokenKey = 'vilio_refresh_token';
  static const _requestTimeout = Duration(seconds: 20);

  final http.Client _client;
  final FlutterSecureStorage _storage;
  final Uri _baseUri;

  static Uri _normaliseBaseUri(String value) {
    final trimmed = value.trim();
    final withTrailingSlash = trimmed.endsWith('/') ? trimmed : '$trimmed/';
    final uri = Uri.tryParse(withTrailingSlash);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) {
      throw ArgumentError.value(
        value,
        'apiBaseUrl',
        'A valid absolute API URL is required.',
      );
    }
    return uri;
  }

  Uri _endpoint(String path) => _baseUri.resolve(path);

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('The API returned an invalid response.');
    }
    return decoded;
  }

  Map<String, dynamic> _firstResult(Map<String, dynamic> body) {
    final result = body['result'];
    if (result is List && result.isNotEmpty && result.first is Map) {
      return Map<String, dynamic>.from(result.first as Map);
    }
    return <String, dynamic>{};
  }

  AuthResult _failureResult(Map<String, dynamic> body) {
    final result = _firstResult(body);
    final code = result['code']?.toString();
    final details = result['details'];

    switch (code) {
      case 'INVALID_CREDENTIALS':
        return const AuthResult(AuthStatus.invalidCredentials);
      case 'ACCOUNT_NOT_VERIFIED':
        return const AuthResult(AuthStatus.unverified);
      case 'ACCOUNT_INACTIVE':
        return const AuthResult(AuthStatus.inactive);
      case 'DUPLICATE_RESOURCE':
        return const AuthResult(AuthStatus.emailTaken);
      case 'INVALID_STATE_TRANSITION':
        return const AuthResult(AuthStatus.invalidLink);
      case 'VALIDATION_ERROR':
        if (_containsEmailField(details)) {
          return const AuthResult(AuthStatus.emailTaken);
        }
    }
    return const AuthResult(AuthStatus.failure);
  }

  bool _containsEmailField(dynamic value) {
    if (value is Map) {
      for (final entry in value.entries) {
        if (entry.key.toString().toLowerCase() == 'email') return true;
        if (_containsEmailField(entry.value)) return true;
      }
    } else if (value is List) {
      return value.any(_containsEmailField);
    }
    return false;
  }

  bool _isSuccess(Map<String, dynamic> body) => body['status'] == 'success';

  Future<http.Response> _post(String path, {Map<String, dynamic>? body}) {
    return _client
        .post(
          _endpoint(path),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(body ?? <String, dynamic>{}),
        )
        .timeout(_requestTimeout);
  }

  Future<http.Response> _get(String path, {Map<String, String>? query}) {
    final uri = _endpoint(path).replace(queryParameters: query);
    return _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(_requestTimeout);
  }

  bool _isNetworkError(Object error) =>
      error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException;

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _post(
        'auth/login/',
        body: {'email': email.trim(), 'password': password},
      );
      final body = _decode(response);
      if (!_isSuccess(body)) return _failureResult(body);

      final data = _firstResult(body)['data'];
      if (data is! Map) return const AuthResult(AuthStatus.failure);
      final access = data['access']?.toString();
      final refresh = data['refresh']?.toString();
      if (access == null || refresh == null) {
        return const AuthResult(AuthStatus.failure);
      }
      await _storage.write(key: _accessTokenKey, value: access);
      await _storage.write(key: _refreshTokenKey, value: refresh);
      return const AuthResult(AuthStatus.success);
    } catch (error) {
      if (_isNetworkError(error)) {
        return const AuthResult(AuthStatus.networkError);
      }
      rethrow;
    }
  }

  @override
  Future<bool> restoreSession() async {
    final refresh = await _storage.read(key: _refreshTokenKey);
    if (refresh == null || refresh.isEmpty) return false;

    try {
      final response = await _post(
        'auth/token/refresh/',
        body: {'refresh': refresh},
      );
      final body = _decode(response);
      if (!_isSuccess(body)) {
        await logout();
        return false;
      }

      final data = _firstResult(body)['data'];
      final access = data is Map ? data['access']?.toString() : null;
      if (access == null || access.isEmpty) {
        await logout();
        return false;
      }
      await _storage.write(key: _accessTokenKey, value: access);

      // The backend currently rotates refresh tokens; retain the replacement
      // when it is returned and otherwise keep the existing refresh token.
      final rotatedRefresh = data is Map ? data['refresh']?.toString() : null;
      if (rotatedRefresh != null && rotatedRefresh.isNotEmpty) {
        await _storage.write(key: _refreshTokenKey, value: rotatedRefresh);
      }
      return true;
    } catch (error) {
      if (_isNetworkError(error) || error is TimeoutException) rethrow;
      await logout();
      return false;
    }
  }

  @override
  Future<void> logout() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  @override
  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _post(
        'auth/register/',
        body: {
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
      final body = _decode(response);
      return _isSuccess(body)
          ? const AuthResult(AuthStatus.success)
          : _failureResult(body);
    } catch (error) {
      if (_isNetworkError(error)) {
        return const AuthResult(AuthStatus.networkError);
      }
      rethrow;
    }
  }

  @override
  Future<AuthResult> resendVerification(String email) async {
    if (email.trim().isEmpty) return const AuthResult(AuthStatus.failure);
    try {
      final response = await _post(
        'auth/resend-verification/',
        body: {'email': email.trim()},
      );
      final body = _decode(response);
      return _isSuccess(body)
          ? const AuthResult(AuthStatus.success)
          : _failureResult(body);
    } catch (error) {
      if (_isNetworkError(error)) {
        return const AuthResult(AuthStatus.networkError);
      }
      rethrow;
    }
  }

  @override
  Future<AuthResult> verifyEmail(String token) async {
    try {
      final response = await _get(
        'auth/verify-email/',
        query: {'token': token},
      );
      final body = _decode(response);
      return _isSuccess(body)
          ? const AuthResult(AuthStatus.success)
          : _failureResult(body);
    } catch (error) {
      if (_isNetworkError(error)) {
        return const AuthResult(AuthStatus.networkError);
      }
      rethrow;
    }
  }

  @override
  Future<AuthResult> continueWithGoogle() async =>
      const AuthResult(AuthStatus.failure);

  @override
  Future<AuthResult> sendResetLink(String email) async =>
      const AuthResult(AuthStatus.failure);

  @override
  Future<AuthResult> resetPassword(String newPassword) async =>
      const AuthResult(AuthStatus.failure);
}
