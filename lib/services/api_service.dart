import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/config/api_config.dart';
import '../core/network/api_result.dart';
import '../models/models.dart';
import 'secure_storage_service.dart';

/// Centralized HTTP API client for Brightside Parent application.
///
/// Security & Architecture:
/// - Environment-based compile-time URL resolution (`ApiConfig`)
/// - Automatic JWT token refresh on HTTP 401 with retry
/// - Storage of tokens in Android Keystore / iOS Keychain via `SecureStorageService`
/// - Safe error sanitization preventing credential/PII leaks in logs
/// - Granular network state categorization
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  http.Client _client = http.Client();
  String? _authToken;
  String? _refreshToken;

  /// Callback dispatched when session has expired and cannot be refreshed
  VoidCallback? onSessionExpired;

  bool _isRefreshing = false;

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

  /// Validates whether a JWT access token is expired based on its standard exp claim
  static bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      String normalized = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }
      final payloadString = utf8.decode(base64Decode(normalized));
      final payload = jsonDecode(payloadString) as Map<String, dynamic>;

      if (payload['exp'] == null) return false;
      final expSeconds = payload['exp'] as int;
      final expTime = DateTime.fromMillisecondsSinceEpoch(expSeconds * 1000);

      // Refresh 30 seconds before expiration to prevent edge-case 401s in flight
      return DateTime.now().isAfter(expTime.subtract(const Duration(seconds: 30)));
    } catch (_) {
      return true;
    }
  }

  // ── Core Network Dispatchers with 401 Token Refresh ─────────────────────────

  Future<ApiResult<T>> _get<T>(
    String path, {
    required T Function(dynamic json) parser,
    Duration? timeout,
    bool isRetry = false,
  }) async {
    final uri = _resolveUri(path);
    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(timeout ?? ApiConfig.requestTimeout);

      if (response.statusCode == 401 && !isRetry && !path.contains('auth/')) {
        final renewed = await _attemptTokenRefresh();
        if (renewed) {
          return await _get<T>(path, parser: parser, timeout: timeout, isRetry: true);
        }
        _notifySessionExpired();
      }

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
    bool isRetry = false,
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

      if (response.statusCode == 401 && !isRetry && !path.contains('auth/')) {
        final renewed = await _attemptTokenRefresh();
        if (renewed) {
          return await _post<T>(path, body: body, parser: parser, timeout: timeout, isRetry: true);
        }
        _notifySessionExpired();
      }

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
    bool isRetry = false,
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

      if (response.statusCode == 401 && !isRetry && !path.contains('auth/')) {
        final renewed = await _attemptTokenRefresh();
        if (renewed) {
          return await _put<T>(path, body: body, parser: parser, timeout: timeout, isRetry: true);
        }
        _notifySessionExpired();
      }

      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleException<T>(e, path);
    }
  }

  Future<ApiResult<T>> _delete<T>(
    String path, {
    Map<String, dynamic>? body,
    required T Function(dynamic json) parser,
    Duration? timeout,
    bool isRetry = false,
  }) async {
    final uri = _resolveUri(path);
    try {
      final response = await _client
          .delete(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout ?? ApiConfig.requestTimeout);

      if (response.statusCode == 401 && !isRetry && !path.contains('auth/')) {
        final renewed = await _attemptTokenRefresh();
        if (renewed) {
          return await _delete<T>(path, body: body, parser: parser, timeout: timeout, isRetry: true);
        }
        _notifySessionExpired();
      }

      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleException<T>(e, path);
    }
  }

  Future<bool> _attemptTokenRefresh() async {
    if (_isRefreshing || _refreshToken == null || _refreshToken!.isEmpty) {
      return false;
    }
    _isRefreshing = true;
    try {
      final refreshRes = await refreshAuthSession();
      if (refreshRes.isSuccess && _authToken != null && _authToken!.isNotEmpty) {
        await SecureStorageService().saveAuthTokens(
          token: _authToken!,
          refreshToken: _refreshToken,
        );
        return true;
      }
    } catch (_) {
      // Do not log refresh error details or credentials
    } finally {
      _isRefreshing = false;
    }
    return false;
  }

  void _notifySessionExpired() {
    clearSession();
    SecureStorageService().clearAuthSession();
    onSessionExpired?.call();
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
        message: 'Could not connect to the Brightside server (${ApiConfig.baseUrl}). Please verify your connection.',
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

      if (_authToken != null) {
        await SecureStorageService().saveAuthTokens(
          token: _authToken!,
          refreshToken: _refreshToken,
        );
      }
      if (result.data!['user'] is Map) {
        final u = result.data!['user'] as Map;
        await SecureStorageService().saveParentProfile(
          id: u['id']?.toString() ?? '',
          name: (u['fullName'] ?? u['name'])?.toString() ?? '',
          email: u['email']?.toString() ?? '',
        );
      }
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

      if (_authToken != null) {
        await SecureStorageService().saveAuthTokens(
          token: _authToken!,
          refreshToken: _refreshToken,
        );
      }
      if (result.data!['user'] is Map) {
        final u = result.data!['user'] as Map;
        await SecureStorageService().saveParentProfile(
          id: u['id']?.toString() ?? '',
          name: (u['fullName'] ?? u['name'])?.toString() ?? '',
          email: u['email']?.toString() ?? '',
        );
      }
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
      if (_authToken != null) {
        await SecureStorageService().saveAuthTokens(
          token: _authToken!,
          refreshToken: _refreshToken,
        );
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
      timeout: const Duration(seconds: 45),
      parser: (json) => json as Map<String, dynamic>,
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _get<Map<String, dynamic>>(
        'parent-portal/dashboard',
        timeout: const Duration(seconds: 45),
        parser: (json) => json as Map<String, dynamic>,
      );
    }

    if (primary.errorType == ApiErrorType.timeout) {
      return _get<Map<String, dynamic>>(
        'parent/me/dashboard',
        timeout: const Duration(seconds: 45),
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
        if (json is Map && json['sessions'] is List) return json['sessions'] as List;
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
          if (json is Map && json['sessions'] is List) return json['sessions'] as List;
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

    List<dynamic> extractReports(dynamic json) {
      if (json is List) return json;
      if (json is Map) {
        final combined = <dynamic>[];
        if (json['latestReport'] is Map) {
          combined.add(json['latestReport']);
        }
        if (json['reports'] is List) {
          for (final r in json['reports'] as List) {
            if (r is Map &&
                json['latestReport'] is Map &&
                r['id'] == (json['latestReport'] as Map)['id']) {
              continue;
            }
            combined.add(r);
          }
        }
        if (combined.isNotEmpty) return combined;
        if (json['data'] is List) return json['data'] as List;
      }
      return [];
    }

    final primary = await _get<List<dynamic>>(
      'parent/me/reports',
      parser: extractReports,
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _get<List<dynamic>>(
        'parent-portal/reports',
        parser: extractReports,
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

  /// Update Parent Portal Settings
  Future<ApiResult<Map<String, dynamic>>> updateParentSettings(Map<String, dynamic> settings) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _put<Map<String, dynamic>>(
      'parent/me/settings',
      body: settings,
      parser: (json) => json is Map<String, dynamic> ? json : {},
    );
  }

  /// Fetch Parent Portal Settings
  Future<ApiResult<Map<String, dynamic>>> getParentSettings() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<Map<String, dynamic>>(
      'parent/me/settings',
      parser: (json) => json is Map<String, dynamic> ? json : {},
    );
  }

  /// Fetch Invoices and Payment History for Authenticated Parent
  Future<ApiResult<List<dynamic>>> getParentInvoices() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final primary = await _get<List<dynamic>>(
      'payments/invoices',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        if (json is Map && json['invoices'] is List) return json['invoices'] as List;
        return [];
      },
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _get<List<dynamic>>(
        'v1/payments/invoices',
        parser: (json) {
          if (json is List) return json;
          if (json is Map && json['data'] is List) return json['data'] as List;
          return [];
        },
      );
    }

    return primary;
  }

  /// Fetch In-App Notifications for Authenticated User
  Future<ApiResult<List<dynamic>>> getNotifications() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<List<dynamic>>(
      'notifications',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        if (json is Map && json['notifications'] is List) return json['notifications'] as List;
        return [];
      },
    );
  }

  /// Mark a specific notification as read
  Future<ApiResult<bool>> markNotificationAsRead(String id) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final uri = _resolveUri('notifications/$id/read');
    try {
      final response = await _client.patch(uri, headers: _headers).timeout(ApiConfig.requestTimeout);
      return ApiResult.success(response.statusCode >= 200 && response.statusCode < 300);
    } catch (e) {
      return _handleException<bool>(e, 'notifications/$id/read');
    }
  }

  /// Mark all notifications as read
  Future<ApiResult<bool>> markAllNotificationsAsRead() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final uri = _resolveUri('notifications/read-all');
    try {
      final response = await _client.patch(uri, headers: _headers).timeout(ApiConfig.requestTimeout);
      return ApiResult.success(response.statusCode >= 200 && response.statusCode < 300);
    } catch (e) {
      return _handleException<bool>(e, 'notifications/read-all');
    }
  }

  /// Fetch Center Announcements
  Future<ApiResult<List<dynamic>>> getAnnouncements() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<List<dynamic>>(
      'announcements',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        return [];
      },
    );
  }

  /// Confirm or respond to an upcoming therapy session
  Future<ApiResult<bool>> confirmSession(
    String sessionId, {
    required String confirmationStatus,
    String? comment,
  }) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final body = {
      'confirmationStatus': confirmationStatus,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    };

    return _post<bool>(
      'parent/me/sessions/$sessionId/confirm',
      body: body,
      parser: (_) => true,
    );
  }

  /// Fetch badges for linked children
  Future<ApiResult<List<dynamic>>> getChildrenBadges() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<List<dynamic>>(
      'parent/children/badges',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        return [];
      },
    );
  }

  /// Fetch schedule and reminders for parent
  Future<ApiResult<Map<String, dynamic>>> getParentSchedule() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<Map<String, dynamic>>(
      'parent/me/schedule',
      parser: (json) => json is Map<String, dynamic> ? json : {},
    );
  }

  /// Fetch Conversations for Authenticated User
  Future<ApiResult<List<dynamic>>> getConversations() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<List<dynamic>>(
      'conversations',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        return [];
      },
    );
  }

  /// Fetch Messages in a Conversation
  Future<ApiResult<List<dynamic>>> getConversationMessages(String conversationId) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<List<dynamic>>(
      'conversations/$conversationId/messages',
      parser: (json) {
        if (json is List) return json;
        if (json is Map && json['data'] is List) return json['data'] as List;
        if (json is Map && json['messages'] is List) return json['messages'] as List;
        return [];
      },
    );
  }

  /// Fetch Paginated Messages in a Conversation
  Future<ApiResult<Map<String, dynamic>>> getConversationMessagesPaginated(
    String conversationId, {
    String? cursor,
    int limit = 30,
  }) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    String path = 'conversations/$conversationId/messages?limit=$limit';
    if (cursor != null && cursor.isNotEmpty) {
      path += '&cursor=${Uri.encodeComponent(cursor)}';
    }

    return _get<Map<String, dynamic>>(
      path,
      parser: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is List) return {'messages': json, 'hasMore': false, 'nextCursor': null};
        return {'messages': [], 'hasMore': false, 'nextCursor': null};
      },
    );
  }

  /// Send Message in a Conversation
  Future<ApiResult<Map<String, dynamic>>> sendConversationMessage(
    String conversationId,
    String content,
  ) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _post<Map<String, dynamic>>(
      'conversations/$conversationId/messages',
      body: {'content': content},
      parser: (json) => json is Map<String, dynamic> ? json : {},
    );
  }

  /// Mark Conversation As Read
  Future<ApiResult<bool>> markConversationAsRead(String conversationId) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _post<bool>(
      'conversations/$conversationId/read',
      body: {},
      parser: (_) => true,
    );
  }

  /// Fetch Message Recipients Available to Authenticated Parent
  Future<ApiResult<List<dynamic>>> getMessageRecipients() async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _get<List<dynamic>>(
      'messages/recipients',
      parser: (json) {
        if (json is Map && json['recipients'] is List) {
          return json['recipients'] as List;
        }
        if (json is List) return json;
        return [];
      },
    );
  }

  /// Send Direct Message (initiates a new direct thread if needed)
  Future<ApiResult<Map<String, dynamic>>> sendDirectMessage({
    required String recipientId,
    required String content,
  }) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    return _post<Map<String, dynamic>>(
      'messages',
      body: {
        'receiverId': recipientId,
        'content': content,
      },
      parser: (json) => json is Map<String, dynamic> ? json : {},
    );
  }

  /// Initialize Chapa Payment Checkout for an Invoice
  Future<ApiResult<Map<String, dynamic>>> initializePayment({
    required String invoiceId,
    String? returnUrl,
  }) async {
    if (_authToken == null) {
      return ApiResult.failure(errorType: ApiErrorType.unauthorized);
    }

    final body = {
      'invoiceId': invoiceId,
      'orderId': invoiceId,
      if (returnUrl != null && returnUrl.isNotEmpty) 'returnUrl': returnUrl,
    };

    final primary = await _post<Map<String, dynamic>>(
      'payments/initialize',
      body: body,
      parser: (json) {
        if (json is Map<String, dynamic>) {
          return {
            'success': json['success'] == true,
            'checkoutUrl': json['checkoutUrl']?.toString() ?? json['data']?['checkoutUrl']?.toString() ?? '',
            'txRef': json['txRef']?.toString() ?? json['data']?['txRef']?.toString() ?? '',
            'isReused': json['isReused'] == true,
          };
        }
        return {'success': false, 'checkoutUrl': '', 'txRef': ''};
      },
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _post<Map<String, dynamic>>(
        'v1/payments/initialize',
        body: body,
        parser: (json) {
          if (json is Map<String, dynamic>) {
            return {
              'success': json['success'] == true,
              'checkoutUrl': json['checkoutUrl']?.toString() ?? json['data']?['checkoutUrl']?.toString() ?? '',
              'txRef': json['txRef']?.toString() ?? json['data']?['txRef']?.toString() ?? '',
              'isReused': json['isReused'] == true,
            };
          }
          return {'success': false, 'checkoutUrl': '', 'txRef': ''};
        },
      );
    }

    return primary;
  }

  /// Verify Transaction with Backend & Chapa Server-Side
  Future<ApiResult<PaymentVerificationResult>> verifyPayment(String txRef) async {
    final cleanRef = Uri.encodeComponent(txRef.trim());
    final primary = await _get<PaymentVerificationResult>(
      'payments/verify/$cleanRef',
      parser: (json) {
        if (json is Map && json['data'] is Map) {
          return PaymentVerificationResult.fromJson(json['data'] as Map<String, dynamic>);
        }
        if (json is Map<String, dynamic>) {
          return PaymentVerificationResult.fromJson(json);
        }
        return PaymentVerificationResult(
          status: PaymentStatus.failed,
          txRef: txRef,
          amount: 0.0,
          currency: 'ETB',
          paymentMethod: 'Chapa',
          message: 'Malformed response from verification server',
        );
      },
    );

    if (primary.isSuccess) return primary;

    if (primary.statusCode == 404) {
      return _get<PaymentVerificationResult>(
        'v1/payments/verify/$cleanRef',
        parser: (json) {
          if (json is Map && json['data'] is Map) {
            return PaymentVerificationResult.fromJson(json['data'] as Map<String, dynamic>);
          }
          if (json is Map<String, dynamic>) {
            return PaymentVerificationResult.fromJson(json);
          }
          return PaymentVerificationResult(
            status: PaymentStatus.failed,
            txRef: txRef,
            amount: 0.0,
            currency: 'ETB',
            paymentMethod: 'Chapa',
            message: 'Malformed response from verification server',
          );
        },
      );
    }

    return primary;
  }

  /// List Supported Banks and Mobile Money Providers
  Future<ApiResult<List<dynamic>>> getPaymentBanks() async {
    return _get<List<dynamic>>(
      'payments/banks',
      parser: (json) {
        if (json is Map && json['data'] is List) return json['data'] as List;
        if (json is List) return json;
        return [];
      },
    );
  }

  // ── Push Notification & Device Token Integration (FCM) ──────────────────────

  /// Registers the device's FCM push token with the authenticated user's account
  Future<ApiResult<Map<String, dynamic>>> registerFcmToken(String token) async {
    final cleanToken = token.trim();
    if (cleanToken.isEmpty) {
      return ApiResult.failure(
        errorType: ApiErrorType.badRequest,
        message: 'Push notification token cannot be empty',
        statusCode: 400,
      );
    }

    return _post<Map<String, dynamic>>(
      'users/me/fcm-token',
      body: {
        'fcmToken': cleanToken,
        'token': cleanToken,
      },
      parser: (json) => json is Map<String, dynamic> ? json : {'success': true},
    );
  }

  /// Removes the device's FCM push token from the backend account upon logout
  Future<ApiResult<Map<String, dynamic>>> unregisterFcmToken(String token) async {
    final cleanToken = token.trim();
    if (cleanToken.isEmpty) {
      return ApiResult.failure(
        errorType: ApiErrorType.badRequest,
        message: 'Push notification token cannot be empty',
        statusCode: 400,
      );
    }

    return _delete<Map<String, dynamic>>(
      'users/me/fcm-token',
      body: {
        'fcmToken': cleanToken,
        'token': cleanToken,
      },
      parser: (json) => json is Map<String, dynamic> ? json : {'success': true},
    );
  }

  /// Dispatches a test push notification to this user's registered devices
  Future<ApiResult<Map<String, dynamic>>> sendTestPushNotification() async {
    return _post<Map<String, dynamic>>(
      'users/me/test-push',
      body: {},
      parser: (json) => json is Map<String, dynamic> ? json : {'success': true},
    );
  }
}
