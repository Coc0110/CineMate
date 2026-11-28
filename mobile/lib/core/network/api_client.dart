import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../constants/api_constants.dart';

/// Ngoại lệ chuẩn hóa khi gọi REST API FastAPI.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Interface trừu tượng cho HTTP client giúp dễ mock trong Widget/Unit tests.
abstract class HttpTransport {
  Future<({int statusCode, String body})> request({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
    Duration timeout,
  });
}

/// Transport mặc định sử dụng `dart:io` `HttpClient` (không cần package ngoài).
class DartIoHttpTransport implements HttpTransport {
  @override
  Future<({int statusCode, String body})> request({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
    Duration timeout = const Duration(seconds: 6),
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client.openUrl(method, uri).timeout(timeout);
      headers.forEach((key, value) {
        req.headers.set(key, value);
      });
      if (body != null && body.isNotEmpty) {
        req.add(utf8.encode(body));
      }
      final res = await req.close().timeout(timeout);
      final responseBody = await utf8.decodeStream(res).timeout(timeout);
      return (statusCode: res.statusCode, body: responseBody);
    } finally {
      client.close(force: true);
    }
  }
}

/// REST API Client dùng chung cho CineMate Mobile App.
/// Tự động đính kèm JWT Bearer Token và chuẩn hóa lỗi từ FastAPI `detail`.
class ApiClient {
  ApiClient({
    String baseUrl = ApiConstants.emulatorBaseUrl,
    HttpTransport? transport,
  })  : _baseUrl = _normalizeBaseUrl(baseUrl),
        _transport = transport ?? DartIoHttpTransport();

  final HttpTransport _transport;
  String _baseUrl;
  String? _accessToken;

  String get baseUrl => _baseUrl;
  String? get accessToken => _accessToken;

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  void setBaseUrl(String url) {
    if (url.trim().isNotEmpty) {
      _baseUrl = _normalizeBaseUrl(url);
    }
  }

  void setAccessToken(String? token) {
    _accessToken = token;
  }

  Map<String, String> buildHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
    };
    if (_accessToken != null && _accessToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Future<dynamic> get(String path, {Map<String, String>? queryParameters}) {
    return _send('GET', path, queryParameters: queryParameters);
  }

  Future<dynamic> post(String path, {Object? body}) {
    return _send('POST', path, body: body);
  }

  Future<dynamic> patch(String path, {Object? body}) {
    return _send('PATCH', path, body: body);
  }

  Future<dynamic> delete(String path) {
    return _send('DELETE', path);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final encodedBody = body == null ? null : jsonEncode(body);
    try {
      final result = await _transport.request(
        method: method,
        uri: uri,
        headers: buildHeaders(),
        body: encodedBody,
        timeout: const Duration(seconds: 6),
      );
      if (result.statusCode >= 200 && result.statusCode < 300) {
        if (result.body.trim().isEmpty) {
          return null;
        }
        return jsonDecode(result.body);
      }
      String detail = 'Lỗi máy chủ (${result.statusCode}).';
      try {
        final decoded = jsonDecode(result.body);
        if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
          detail = decoded['detail'].toString();
        }
      } catch (_) {
        // Bỏ qua nếu body không phải JSON.
      }
      throw ApiException(message: detail, statusCode: result.statusCode);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(message: 'Hết thời gian kết nối tới máy chủ FastAPI.');
    } on SocketException {
      throw const ApiException(message: 'Không thể kết nối tới Backend FastAPI.');
    } catch (err) {
      throw ApiException(message: 'Lỗi kết nối mạng: $err');
    }
  }
}
