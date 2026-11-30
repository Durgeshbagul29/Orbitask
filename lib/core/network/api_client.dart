import 'dart:async' as async;
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import '../error/api_error_handler.dart';
import '../storage/auth_storage.dart';
import '../storage/session_manager.dart';

/// Production-ready HTTP API Client with automatic token injection, resilient timeout handling,
/// transient error retry, socket pool recycling, comprehensive logging, and centralized error parsing.
class ApiClient {
  ApiClient._();

  static http.Client? _customClient;

  /// Creates a tuned HTTP client with connection timeouts and idle socket recycling
  static http.Client _createClient() {
    final ioHttpClient = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12)
      ..idleTimeout = const Duration(seconds: 15);
    return IOClient(ioHttpClient);
  }

  /// Returns active HTTP client or initializes a fresh one
  static http.Client get _client {
    return _customClient ??= _createClient();
  }

  /// Reset the HTTP client connection pool if a connection stalls or fails
  static void resetClient() {
    try {
      _customClient?.close();
    } catch (_) {}
    _customClient = null;
  }

  /// Default timeout for standard JSON API requests (18 seconds)
  static const Duration timeoutDuration = Duration(seconds: 18);

  /// Checks if an error is transient (timeout, aborted connection, broken socket)
  static bool _isTransientNetworkError(dynamic error) {
    if (error is async.TimeoutException || error is SocketException)
      return true;
    final errStr = error.toString().toLowerCase();
    return errStr.contains('timeoutexception') ||
        errStr.contains('future not completed') ||
        errStr.contains('connection closed') ||
        errStr.contains('connection reset') ||
        errStr.contains('broken pipe') ||
        errStr.contains('network is unreachable') ||
        errStr.contains('failed host lookup') ||
        errStr.contains('software caused connection abort') ||
        errStr.contains('clientexception');
  }

  /// Executes an HTTP request with automatic retry for transient socket/timeout errors
  static Future<http.Response> _executeWithRetry({
    required String method,
    required String url,
    required Future<http.Response> Function(http.Client client) action,
    int maxRetries = 1,
    Duration timeout = timeoutDuration,
  }) async {
    int attempts = 0;
    while (true) {
      attempts++;
      try {
        final client = _client;
        final response = await action(client).timeout(timeout);
        return response;
      } catch (e) {
        final isTransient = _isTransientNetworkError(e);
        if (isTransient) {
          resetClient(); // Always close stuck connection pool
        }

        if (attempts <= maxRetries && isTransient) {
          debugPrint(
              '🔄 [API RETRY] Attempt $attempts failed with ($e) on [$method] $url. Retrying with fresh socket in 600ms...');
          await Future.delayed(const Duration(milliseconds: 600));
          continue;
        }

        _logError(method, url, e);
        throw ApiErrorHandler.handle(e);
      }
    }
  }

  /// Builds headers with optional auth token
  static Map<String, String> _buildHeaders({
    Map<String, String>? customHeaders,
    bool requiresAuth = true,
  }) {
    final headers = <String, String>{
      ApiConfig.headerAccept: ApiConfig.contentTypeJson,
      ApiConfig.headerContentType: ApiConfig.contentTypeJson,
    };

    if (requiresAuth) {
      final token = AuthStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers[ApiConfig.headerAuthorization] = 'Bearer $token';
      }
    }

    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    return headers;
  }

  /// Performs a GET request with automatic retry on transient failure
  static Future<Map<String, dynamic>> get(
    String url, {
    Map<String, String>? headers,
    bool requiresAuth = true,
    Duration? timeout,
    int maxRetries = 1,
  }) async {
    final uri = Uri.parse(url);
    final finalHeaders = _buildHeaders(
      customHeaders: headers,
      requiresAuth: requiresAuth,
    );

    _logRequest('GET', url, headers: finalHeaders);

    final response = await _executeWithRetry(
      method: 'GET',
      url: url,
      action: (client) => client.get(uri, headers: finalHeaders),
      timeout: timeout ?? timeoutDuration,
      maxRetries: maxRetries,
    );

    _logResponse('GET', url, response.statusCode, response.body);
    return _processResponse(response, requiresAuth: requiresAuth);
  }

  /// Performs a POST request with automatic retry on transient failure
  static Future<Map<String, dynamic>> post(
    String url, {
    dynamic body,
    Map<String, String>? headers,
    bool requiresAuth = true,
    Duration? timeout,
    int maxRetries = 1,
  }) async {
    final uri = Uri.parse(url);
    final finalHeaders = _buildHeaders(
      customHeaders: headers,
      requiresAuth: requiresAuth,
    );

    final encodedBody =
        body is String ? body : (body != null ? jsonEncode(body) : null);

    _logRequest('POST', url, headers: finalHeaders, body: body);

    final response = await _executeWithRetry(
      method: 'POST',
      url: url,
      action: (client) =>
          client.post(uri, headers: finalHeaders, body: encodedBody),
      timeout: timeout ?? timeoutDuration,
      maxRetries: maxRetries,
    );

    _logResponse('POST', url, response.statusCode, response.body);
    return _processResponse(response, requiresAuth: requiresAuth);
  }

  /// Performs a multipart POST request (for voice notes and file attachments).
  static Future<Map<String, dynamic>> postMultipart(
    String url, {
    Map<String, String> fields = const {},
    Map<String, String> files = const {},
    List<http.MultipartFile>? customFiles,
    String? mimeType,
    Map<String, String>? headers,
    bool requiresAuth = true,
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final uri = Uri.parse(url);
    final request = http.MultipartRequest('POST', uri);

    if (requiresAuth) {
      final token = AuthStorage.getToken();
      if (token != null && token.isNotEmpty) {
        request.headers[ApiConfig.headerAuthorization] = 'Bearer $token';
      }
    }
    request.headers[ApiConfig.headerAccept] = ApiConfig.contentTypeJson;
    if (headers != null) request.headers.addAll(headers);

    request.fields.addAll(fields);

    for (final entry in files.entries) {
      try {
        final multipartFile = await http.MultipartFile.fromPath(
          entry.key,
          entry.value,
          contentType: mimeType != null ? parseMimeType(mimeType) : null,
        );
        request.files.add(multipartFile);
      } catch (e) {
        debugPrint('[ApiClient] Failed to attach file "${entry.value}": $e');
        rethrow;
      }
    }

    if (customFiles != null && customFiles.isNotEmpty) {
      request.files.addAll(customFiles);
    }

    debugPrint(
        '🌐 [API MULTIPART] [POST] $url fields=$fields files=${files.keys.toList()} customFiles=${customFiles?.length ?? 0}');

    try {
      final client = _client;
      final streamedResponse = await client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);
      _logResponse('POST(multipart)', url, response.statusCode, response.body);
      return _processResponse(response, requiresAuth: requiresAuth);
    } catch (e) {
      resetClient();
      _logError('POST(multipart)', url, e);
      throw ApiErrorHandler.handle(e);
    }
  }

  static http.MediaType? parseMimeType(String mime) {
    final parts = mime.split('/');
    if (parts.length == 2) return http.MediaType(parts[0], parts[1]);
    return null;
  }

  /// Performs a PUT request with automatic retry on transient failure
  static Future<Map<String, dynamic>> put(
    String url, {
    dynamic body,
    Map<String, String>? headers,
    bool requiresAuth = true,
    Duration? timeout,
    int maxRetries = 1,
  }) async {
    final uri = Uri.parse(url);
    final finalHeaders = _buildHeaders(
      customHeaders: headers,
      requiresAuth: requiresAuth,
    );

    final encodedBody =
        body is String ? body : (body != null ? jsonEncode(body) : null);

    _logRequest('PUT', url, headers: finalHeaders, body: body);

    final response = await _executeWithRetry(
      method: 'PUT',
      url: url,
      action: (client) =>
          client.put(uri, headers: finalHeaders, body: encodedBody),
      timeout: timeout ?? timeoutDuration,
      maxRetries: maxRetries,
    );

    _logResponse('PUT', url, response.statusCode, response.body);
    return _processResponse(response, requiresAuth: requiresAuth);
  }

  /// Performs a DELETE request with automatic retry on transient failure
  static Future<Map<String, dynamic>> delete(
    String url, {
    dynamic body,
    Map<String, String>? headers,
    bool requiresAuth = true,
    Duration? timeout,
    int maxRetries = 1,
  }) async {
    final uri = Uri.parse(url);
    final finalHeaders = _buildHeaders(
      customHeaders: headers,
      requiresAuth: requiresAuth,
    );

    final encodedBody =
        body is String ? body : (body != null ? jsonEncode(body) : null);

    _logRequest('DELETE', url, headers: finalHeaders, body: body);

    final response = await _executeWithRetry(
      method: 'DELETE',
      url: url,
      action: (client) =>
          client.delete(uri, headers: finalHeaders, body: encodedBody),
      timeout: timeout ?? timeoutDuration,
      maxRetries: maxRetries,
    );

    _logResponse('DELETE', url, response.statusCode, response.body);
    return _processResponse(response, requiresAuth: requiresAuth);
  }

  /// Processes HTTP response and decodes JSON, handling 401 and throwing typed AppException
  static Map<String, dynamic> _processResponse(
    http.Response response, {
    bool requiresAuth = true,
  }) {
    final statusCode = response.statusCode;
    final rawBody = response.body;

    // Global 401 Unauthorized handling for authenticated requests
    if (statusCode == 401 && requiresAuth) {
      unawaited(SessionManager.instance.handleUnauthorized());
    }

    if (statusCode >= 200 && statusCode < 300) {
      if (rawBody.isEmpty) return <String, dynamic>{};
      try {
        final decoded = jsonDecode(rawBody);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        return {'data': decoded};
      } catch (e) {
        throw const FormatException('Invalid JSON payload received');
      }
    }

    // Throw structured exception with body and status code
    throw ApiErrorHandler.handle(
      null,
      statusCode: statusCode,
      rawBody: rawBody,
    );
  }

  /// Formatted debugPrint for outgoing API requests
  static void _logRequest(
    String method,
    String url, {
    Map<String, String>? headers,
    dynamic body,
  }) {
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('🌐 [API REQUEST] [$method] $url');
    if (body != null) {
      if (body is Map) {
        final safeMap = Map<String, dynamic>.from(body);
        if (safeMap.containsKey('password')) safeMap['password'] = '******';
        if (safeMap.containsKey('token')) safeMap['token'] = '******';
        debugPrint('📦 Payload: ${jsonEncode(safeMap)}');
      } else {
        debugPrint('📦 Payload: $body');
      }
    }
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  /// Formatted debugPrint for incoming API responses
  static void _logResponse(
    String method,
    String url,
    int statusCode,
    String rawBody,
  ) {
    final isSuccess = statusCode >= 200 && statusCode < 300;
    final statusEmoji = isSuccess ? '✅' : '⚠️';
    debugPrint('----------------------------------------------------');
    debugPrint('$statusEmoji [API RESPONSE] [$method] $statusCode -> $url');
    if (rawBody.isNotEmpty) {
      try {
        final parsed = jsonDecode(rawBody);
        const encoder = JsonEncoder.withIndent('  ');
        final prettyJson = encoder.convert(parsed);
        debugPrint('📥 Response Data:\n$prettyJson');
      } catch (_) {
        debugPrint('📥 Response Data (Raw):\n$rawBody');
      }
    } else {
      debugPrint('📥 Response Data: [Empty Body]');
    }
    debugPrint('----------------------------------------------------');
  }

  /// Formatted debugPrint for API error exceptions
  static void _logError(String method, String url, dynamic error) {
    debugPrint('❌ [API ERROR] [$method] $url -> $error');
  }
}
