import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Secure token and credential storage service.
///
/// Uses:
/// - Android: Android Keystore-backed EncryptedSharedPreferences (AES-256 GCM)
/// - iOS: Apple Keychain Services with `first_unlock` accessibility
/// - Windows / Linux / macOS / Web: Platform-native secure storage or fallback
///
/// Note: On rooted or jailbroken devices, kernel-level hooks may compromise
/// hardware storage, but this implementation adheres to industry best practices
/// by never storing authentication credentials in plaintext XML or UserDefaults.
class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  static const String _keyAuthToken = 'bp_secure_auth_token';
  static const String _keyRefreshToken = 'bp_secure_refresh_token';
  static const String _keyParentProfile = 'bp_secure_parent_profile';
  static const String _keyBiometricsEnabled = 'bp_biometrics_enabled';
  static const String _keyFcmToken = 'bp_secure_fcm_token';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      resetOnError: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  /// Saves the active JWT authentication and refresh tokens
  Future<void> saveAuthTokens({
    required String token,
    String? refreshToken,
  }) async {
    await _storage.write(key: _keyAuthToken, value: token);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _keyRefreshToken, value: refreshToken);
    }
  }

  /// Retrieves the saved JWT access token
  Future<String?> getAuthToken() async {
    try {
      return await _storage.read(key: _keyAuthToken);
    } catch (e) {
      debugPrint('[SecureStorageService] Error reading auth token: $e');
      return null;
    }
  }

  /// Retrieves the saved JWT refresh token
  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _keyRefreshToken);
    } catch (e) {
      debugPrint('[SecureStorageService] Error reading refresh token: $e');
      return null;
    }
  }

  /// Saves basic parent profile metadata securely
  Future<void> saveParentProfile({
    required String id,
    required String name,
    required String email,
  }) async {
    final profileJson = jsonEncode({
      'id': id,
      'name': name,
      'email': email,
    });
    await _storage.write(key: _keyParentProfile, value: profileJson);
  }

  /// Retrieves the saved parent profile
  Future<Map<String, String>?> getParentProfile() async {
    try {
      final raw = await _storage.read(key: _keyParentProfile);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k, v?.toString() ?? ''));
      }
    } catch (e) {
      debugPrint('[SecureStorageService] Error reading parent profile: $e');
    }
    return null;
  }

  /// Saves the active Firebase Cloud Messaging device push token
  Future<void> saveFcmToken(String token) async {
    await _storage.write(key: _keyFcmToken, value: token);
  }

  /// Retrieves the saved Firebase Cloud Messaging device push token
  Future<String?> getFcmToken() async {
    try {
      return await _storage.read(key: _keyFcmToken);
    } catch (e) {
      debugPrint('[SecureStorageService] Error reading FCM token: $e');
      return null;
    }
  }

  /// Removes the device push token upon logout
  Future<void> deleteFcmToken() async {
    try {
      await _storage.delete(key: _keyFcmToken);
    } catch (e) {
      debugPrint('[SecureStorageService] Error deleting FCM token: $e');
    }
  }

  /// Clears all authentication credentials and sensitive session tokens
  Future<void> clearAuthSession() async {
    try {
      await _storage.delete(key: _keyAuthToken);
      await _storage.delete(key: _keyRefreshToken);
      await _storage.delete(key: _keyParentProfile);
      await _storage.delete(key: _keyFcmToken);
    } catch (e) {
      debugPrint('[SecureStorageService] Error clearing auth session: $e');
    }
  }

  /// Biometric preference toggle
  Future<void> setBiometricsEnabled(bool enabled) async {
    await _storage.write(
      key: _keyBiometricsEnabled,
      value: enabled ? 'true' : 'false',
    );
  }

  Future<bool> isBiometricsEnabled() async {
    try {
      final val = await _storage.read(key: _keyBiometricsEnabled);
      return val == 'true';
    } catch (_) {
      return false;
    }
  }

  /// One-time migration: securely imports legacy plaintext tokens from
  /// SharedPreferences into FlutterSecureStorage, then wipes them from SharedPreferences.
  Future<void> migrateLegacyTokensFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final legacyToken = prefs.getString('auth_token');
      if (legacyToken != null && legacyToken.isNotEmpty) {
        final existingSecure = await getAuthToken();
        if (existingSecure == null || existingSecure.isEmpty) {
          await saveAuthTokens(token: legacyToken);
        }
        // Purge plaintext token from SharedPreferences
        await prefs.remove('auth_token');
      }
    } catch (e) {
      debugPrint('[SecureStorageService] Migration error: $e');
    }
  }
}
