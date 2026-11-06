import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/config/api_config.dart';
import '../core/network/api_result.dart';

/// Centralized HTTP API client for Brightside Parent application.
///
/// Features:
/// - Environment-based compile-time URL resolution (`ApiConfig`)
/// - Granular network error categorization (no internet, timeout, server down)
/// - Configurable request timeouts
/// - Bearer token injection
/// - Resilient route resolution (/api/parent/me and /api/parent-portal)
/// - Safe error sanitization preventing technical leakages to UI
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  http.Client _client = http.Client();
  String? _authToken;
  String? _refreshToken;

  /// Visible for testing to inject mock HTTP clients
  @visibleForTesting
  void setMockClient(http.Client client) {
    _client = client;
  }

  /// Active base URL from ApiConfig or runtime override
  String get baseUrl => ApiConfig.baseUrl;

  String? get authToken => _authToken;
  String? get refreshToken => _refreshToken;

  void setBaseUrl(String url) {
    ApiConfig.setRuntimeBaseUrl(url);
  }

  void setAuthToken(String? token) {
    _authToken = token;
  }

  void setRefreshToken(String? token) {
    _refreshToken = token;
  }

  void clearSession() {
    _authToken = null;
    _refreshToken = null;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // ── Core Network Dispatchers ────────────────────────────────────────────────

  Future<ApiResult<T>> _get<T>(
    String path, {
    required T Function(dynamic json) parser,
    Duration? timeout,
  }) async {
    final uri = _resolveUri(path);
    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(timeout ?? ApiConfig.requestTimeout);

      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleException<T>(e, path);
    }
  }

  Future<ApiResult<T>> _post<T>(
    String path, {
    Map<String, dynamic>? body,
    required T Function(dynamic json) parser,
    Duration? timeout,
  }) async {
    final uri = _resolveUri(path);
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout ?? ApiConfig.requestTimeout);

      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleException<T>(e, path);
    }
  }

  Future<ApiResult<T>> _put<T>(
    String path, {
    Map<String, dynamic>? body,
    required T Function(dynamic json) parser,
    Duration? timeout,
  }) async {
    final uri = _resolveUri(path);
    try {
      final response = await _client
          .put(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout ?? ApiConfig.requestTimeout);

      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleException<T>(e, path);
    }
  }

  // ── Response Parsing & Error Handling ───────────────────────────────────────

  Uri _resolveUri(String path) {
    final base = baseUrl;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('$base/$cleanPath');
  }

  ApiResult<T> _processResponse<T>(
    http.Response response,
    T Function(dynamic json) parser,
  ) {
    final statusCode = response.statusCode;

    // Successful HTTP 2xx
    if (statusCode >= 200 && statusCode < 300) {
      if (response.body.isEmpty) {
        try {
          return ApiResult.success(parser(null), statusCode: statusCode);
        } catch (_) {
          return ApiResult.success(null as T, statusCode: statusCode);
        }
      }

      try {
        final decoded = jsonDecode(response.body);
        final data = parser(decoded);
        return ApiResult.success(data, statusCode: statusCode);
      } catch (e) {
        debugPrint('[ApiService] JSON parse error: $e');
        return ApiResult.failure(
          errorType: ApiErrorType.formatError,
          statusCode: statusCode,
        );
      }
    }

    // Extract user-safe error message from response JSON if provided
    String? safeMessage;
    try {
      final errorJson = jsonDecode(response.body);
      if (errorJson is Map) {
        final rawMsg = errorJson['message'] ?? errorJson['error'];
        if (rawMsg is String && rawMsg.trim().isNotEmpty) {
          safeMessage = _sanitizeErrorMessage(rawMsg);
        }
      }
    } catch (_) {}

    // Map HTTP Status Codes
    switch (statusCode) {
      case 400:
        return ApiResult.failure(
          errorType: ApiErrorType.badRequest,
          message: safeMessage ?? ApiErrorType.badRequest.userSafeMessage,
          statusCode: statusCode,
        );
      case 401:
        return ApiResult.failure(
          errorType: ApiErrorType.unauthorized,
          message: safeMessage ?? ApiErrorType.unauthorized.userSafeMessage,
          statusCode: statusCode,
        );
      case 403:
        return ApiResult.failure(
          errorType: ApiErrorType.forbidden,
          message: safeMessage ?? ApiErrorType.forbidden.userSafeMessage,
          statusCode: statusCode,
        );
      case 404:
        return ApiResult.failure(
          errorType: ApiErrorType.notFound,
          message: safeMessage ?? ApiErrorType.notFound.userSafeMessage,
          statusCode: statusCode,
        );
      case 500:
      case 502:
      case 503:
      case 504:
        return ApiResult.failure(
          errorType: ApiErrorType.serverUnavailable,
          message: safeMessage ?? ApiErrorType.serverUnavailable.userSafeMessage,
          statusCode: statusCode,
        );
      default:
        return ApiResult.failure(
          errorType: ApiErrorType.unknown,
          message: safeMessage ?? 'Server returned status code $statusCode',
          statusCode: statusCode,
        );
    }
  }

  ApiResult<T> _handleException<T>(Object error, String path) {
    debugPrint('[ApiService] Request failed on $path: $error');

    if (error is TimeoutException) {
      return ApiResult.failure(
        errorType: ApiErrorType.timeout,
      );
    }

    if (error is SocketException) {
      return ApiResult.failure(
        errorType: ApiErrorType.noInternet,
      );
    }

    if (error is http.ClientException) {
      return ApiResult.failure(
        errorType: ApiErrorType.noInternet,
        message: 'Could not connect to the Brightside server. Please verify your connection.',
      );
    }

    if (error is FormatException) {
      return ApiResult.failure(
        errorType: ApiErrorType.formatError,
      );
    }

    return ApiResult.failure(
      errorType: ApiErrorType.unknown,
      message: 'Connection error. Please try again.',
    );
  }

  /// Sanitizes backend error strings to prevent leaking database details or internal paths
  String _sanitizeErrorMessage(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('prisma') ||
        lower.contains('database') ||
        lower.contains('syntaxerror') ||
        lower.contains('at ') ||
        lower.contains('select ') ||
        lower.contains('insert into')) {
      return 'The server encountered an error processing your request.';
    }
    return message;
  }

  // ── Authentication Endpoints ────────────────────────────────────────────────

  /// Login with email or phone identifier and password
  Future<ApiResult<Map<String, dynamic>>> login({
    required String identifier,
    required String password,
  }) async {
    final result = await _post<Map<String, dynamic>>(
      'auth/login',
      body: {
        'identifier': identifier.trim(),
        'password': password,
        'role': 'PARENT',
      },
      parser: (json) => json as Map<String, dynamic>,
    );

    if (result.isSuccess && result.data != null) {
      _authToken = result.data!['token'] as String?;
      _refreshToken = result.data!['refreshToken'] as String?;
    }
    return result;
  }

  /// Quick Portal Login for parents (Demo / Testing access)
  Future<ApiResult<Map<String, dynamic>>> quickParentLogin() async {
    final result = await _post<Map<String, dynamic>>(
      'auth/portal-login',
      body: {'role': 'PARENT'},
      parser: (json) => json as Map<String, dynamic>,
    );

    if (result.isSuccess && result.data != null) {
      _authToken = result.data!['token'] as String?;
      _refreshToken = result.data!['refreshToken'] as String?;
    }
    return result;
  }

  /// Refresh active session JWT using stored refresh token
  Future<ApiResult<Map<String, dynamic>>> refreshAuthSession() async {
    if (_refreshToken == null || _refreshToken!.isEmpty) {
      return ApiResult.failure(
        errorType: ApiErrorType.unauthorized,
        message: 'No refresh token available.',
      );
    }

    final result = await _post<Map<String, dynamic>>(
      'auth/refresh',
      body: {'refreshToken': _refreshToken},
      parser: (json) => json as Map<String, dynamic>,
    );

    if (result.isSuccess && result.data != null) {
      _authToken = result.data!['token'] as String?;
      if (result.data!['refreshToken'] != null) {
        _refreshToken = result.data!['refreshToken'] as String?;
      }
    }
    return result;
  }

  /// Checks server health status (`GET /api/health` or `GET /health`)
  Future<ApiResult<Map<String, dynamic>>> checkHealth() async {
    return _get<Map<String, dynamic>>(
      'health',
      parser: (json) => json is Map<String, dynamic> ? json : {'status': 'ok'},
      timeout: const Duration(seconds: 5),
    );
  }

  // ── Parent Portal Endpoints ─────────────────────────────────────────────────

  /// Fetch Parent Dashboard Overview.
  ///
  /// Requests `/parent/me/dashboard` with fallback to `/parent-portal/dashboard`.
  Future<ApiResult<Map<String, dynamic>>> getParentDashboard() async {
    if (_authToken == null) {
      return ApiResult.failure(
        errorType: ApiErrorType.unauthorized,
        message: 'Authentication required.',
      );
    }

    final primary = await _get<Map<String, dynamic>>(
      'parent/me/dashboard',
      parser: (json) => json as Map<String, dynamic>,
    );

    if (primary.isSuccess) return primary;

    // Fallback to alias route if 404
    if (primary.statusCode == 404) {
      return _get<Map<String, dynamic>>(
        'parent-portal/dashboard',
        parser: (json) => json as Map<String, dynamic>,
      );
    }

    return primary;
  }

  /// Fetch Linked Children for authenticated parent
  Future<ApiResult<List<dynamic>>> getMyChildren() async {
    if (_authToken == null) {
      return ApiResult.failure(
        errorType: ApiErrorType.unauthorized,
      );
    }

    return _get<List<dynamic>>(
      'parent/me/children',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        if (json is Map && json['children'] is List) return json['children'] as List;
        return [];
      },
    );
  }

  /// Fetch Child Review (timeline events, attendance, goals)
  Future<ApiResult<Map<String, dynamic>>> getChildReview(String studentId) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<Map<String, dynamic>>(
      'parent/me/children/$studentId/review',
      parser: (json) => json as Map<String, dynamic>,
    );
  }

  /// Fetch Student Progress Metrics
  Future<ApiResult<Map<String, dynamic>>> getParentProgress() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<Map<String, dynamic>>(
      'parent/me/progress',
      parser: (json) => json as Map<String, dynamic>,
    );
  }

  /// Fetch Therapy Sessions
  Future<ApiResult<List<dynamic>>> getParentSessions() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final primary = await _get<List<dynamic>>(
      'parent/me/sessions',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        return [];
      },
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _get<List<dynamic>>(
        'parent-portal/sessions',
        parser: (json) {
          if (json is List) return json;
          if (json is Map && json['data'] is List) return json['data'] as List;
          return [];
        },
      );
    }

    return primary;
  }

  /// Fetch Reports & Session Notes
  Future<ApiResult<List<dynamic>>> getParentReports() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final primary = await _get<List<dynamic>>(
      'parent/me/reports',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        return [];
      },
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _get<List<dynamic>>(
        'parent-portal/reports',
        parser: (json) {
          if (json is List) return json;
          if (json is Map && json['data'] is List) return json['data'] as List;
          return [];
        },
      );
    }

    return primary;
  }

  /// Submit comment/feedback on a session note
  Future<ApiResult<bool>> submitSessionNoteComment({
    required String noteId,
    required String comment,
  }) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final primary = await _post<bool>(
      'parent/me/session-notes/$noteId/comment',
      body: {'comment': comment.trim()},
      parser: (_) => true,
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _post<bool>(
        'parent-portal/session-notes/$noteId/comment',
        body: {'comment': comment.trim()},
        parser: (_) => true,
      );
    }

    return primary;
  }

  /// Fetch Home Support Articles
  Future<ApiResult<List<dynamic>>> getHomeSupportArticles() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final primary = await _get<List<dynamic>>(
      'parent/me/home-support-articles',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        return [];
      },
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _get<List<dynamic>>(
        'parent-portal/home-support-articles',
        parser: (json) {
          if (json is List) return json;
          if (json is Map && json['data'] is List) return json['data'] as List;
          return [];
        },
      );
    }

    return primary;
  }
}
