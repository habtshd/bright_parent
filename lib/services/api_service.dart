import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String _baseUrl = 'http://localhost:3005/api';
  String? _authToken;

  String get baseUrl => _baseUrl;
  String? get authToken => _authToken;

  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  void setAuthToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  /// Login with email/phone and password
  Future<Map<String, dynamic>?> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/auth/login'),
            headers: _headers,
            body: jsonEncode({
              'identifier': identifier,
              'password': password,
              'role': 'PARENT',
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        _authToken = data['token'] as String?;
        return data;
      }
    } catch (e) {
      debugPrint('[ApiService] login error: $e');
    }
    return null;
  }

  /// Quick Portal Demo Login for Parent
  Future<Map<String, dynamic>?> quickParentLogin() async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/auth/portal-login'),
            headers: _headers,
            body: jsonEncode({
              'role': 'PARENT',
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        _authToken = data['token'] as String?;
        return data;
      }
    } catch (e) {
      debugPrint('[ApiService] quickParentLogin error: $e');
    }
    return null;
  }

  /// Fetch Parent Dashboard Data
  Future<Map<String, dynamic>?> getParentDashboard() async {
    if (_authToken == null) return null;
    try {
      final res = await http
          .get(
            Uri.parse('$_baseUrl/parent-portal/dashboard'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('[ApiService] getParentDashboard error: $e');
    }
    return null;
  }

  /// Fetch Linked Children
  Future<List<dynamic>?> getMyChildren() async {
    if (_authToken == null) return null;
    try {
      final res = await http
          .get(
            Uri.parse('$_baseUrl/parent-portal/children'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) return data;
        if (data is Map && data['data'] is List) return data['data'] as List;
        if (data is Map && data['children'] is List) return data['children'] as List;
      }
    } catch (e) {
      debugPrint('[ApiService] getMyChildren error: $e');
    }
    return null;
  }

  /// Fetch Student Progress Metrics
  Future<Map<String, dynamic>?> getParentProgress() async {
    if (_authToken == null) return null;
    try {
      final res = await http
          .get(
            Uri.parse('$_baseUrl/parent-portal/progress'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('[ApiService] getParentProgress error: $e');
    }
    return null;
  }

  /// Fetch Sessions
  Future<List<dynamic>?> getParentSessions() async {
    if (_authToken == null) return null;
    try {
      final res = await http
          .get(
            Uri.parse('$_baseUrl/parent-portal/sessions'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) return data;
        if (data is Map && data['data'] is List) return data['data'] as List;
      }
    } catch (e) {
      debugPrint('[ApiService] getParentSessions error: $e');
    }
    return null;
  }

  /// Fetch Reports & Session Notes
  Future<List<dynamic>?> getParentReports() async {
    if (_authToken == null) return null;
    try {
      final res = await http
          .get(
            Uri.parse('$_baseUrl/parent-portal/reports'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) return data;
        if (data is Map && data['data'] is List) return data['data'] as List;
      }
    } catch (e) {
      debugPrint('[ApiService] getParentReports error: $e');
    }
    return null;
  }

  /// Submit comment/feedback on session note
  Future<bool> submitSessionNoteComment({
    required String noteId,
    required String comment,
  }) async {
    if (_authToken == null) return false;
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/parent-portal/session-notes/$noteId/comment'),
            headers: _headers,
            body: jsonEncode({
              'comment': comment,
            }),
          )
          .timeout(const Duration(seconds: 5));

      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      debugPrint('[ApiService] submitSessionNoteComment error: $e');
      return false;
    }
  }

  /// Fetch Home Support Articles
  Future<List<dynamic>?> getHomeSupportArticles() async {
    if (_authToken == null) return null;
    try {
      final res = await http
          .get(
            Uri.parse('$_baseUrl/parent-portal/home-support-articles'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) return data;
        if (data is Map && data['data'] is List) return data['data'] as List;
      }
    } catch (e) {
      debugPrint('[ApiService] getHomeSupportArticles error: $e');
    }
    return null;
  }
}

