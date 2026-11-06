import 'package:flutter/foundation.dart';

/// Supported application environments
enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'production':
      case 'prod':
        return AppEnvironment.production;
      case 'staging':
      case 'stage':
        return AppEnvironment.staging;
      case 'development':
      case 'dev':
      default:
        return AppEnvironment.development;
    }
  }
}

/// Centralized API and environment configuration.
///
/// Supports compile-time environment injection via `--dart-define`:
///   - `--dart-define=API_URL=https://api.your-domain.com/api`
///   - `--dart-define=APP_ENV=production|staging|development`
///   - `--dart-define=API_HOST=192.168.1.50` (for physical device LAN testing)
///   - `--dart-define=API_PORT=3005`
///   - `--dart-define=API_TIMEOUT_SECONDS=15`
class ApiConfig {
  static const String _definedEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String _definedApiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: '',
  );

  static const String _definedHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: '',
  );

  static const int _definedPort = int.fromEnvironment(
    'API_PORT',
    defaultValue: 3005,
  );

  static const int _definedTimeoutSeconds = int.fromEnvironment(
    'API_TIMEOUT_SECONDS',
    defaultValue: 15,
  );

  // Runtime override for testing/debugging
  static String? _runtimeBaseUrl;

  /// Current active environment
  static AppEnvironment get environment => AppEnvironment.fromString(_definedEnv);

  static bool get isProduction => environment == AppEnvironment.production;
  static bool get isStaging => environment == AppEnvironment.staging;
  static bool get isDevelopment => environment == AppEnvironment.development;

  /// Whether a custom production API_URL was explicitly supplied at compile time
  static bool get hasExplicitProductionUrl => _definedApiUrl.isNotEmpty;

  /// Resolves the base URL for the active environment and platform
  static String get baseUrl {
    if (_runtimeBaseUrl != null && _runtimeBaseUrl!.isNotEmpty) {
      return _trimTrailingSlash(_runtimeBaseUrl!);
    }

    // 1. Explicit API_URL takes absolute precedence across all environments
    if (_definedApiUrl.isNotEmpty) {
      return _trimTrailingSlash(_definedApiUrl);
    }

    // 2. Environment-specific routing
    switch (environment) {
      case AppEnvironment.production:
        // Production requires API_URL via --dart-define. We provide a safe,
        // configurable placeholder when not explicitly supplied.
        return 'https://api.brightside.org/api';

      case AppEnvironment.staging:
        return 'https://staging-api.brightside.org/api';

      case AppEnvironment.development:
        return _resolveLocalDevelopmentUrl();
    }
  }

  /// Sets a runtime base URL override (useful for developer settings or testing)
  static void setRuntimeBaseUrl(String? url) {
    _runtimeBaseUrl = url;
  }

  /// Request timeout duration
  static Duration get requestTimeout => Duration(seconds: _definedTimeoutSeconds);

  /// Resolves the local development URL depending on device/platform
  static String _resolveLocalDevelopmentUrl() {
    // 1. Explicit LAN host provided (e.g. --dart-define=API_HOST=192.168.1.100)
    if (_definedHost.isNotEmpty) {
      return 'http://$_definedHost:$_definedPort/api';
    }

    // 2. Android Emulator routes host machine loopback through 10.0.2.2
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$_definedPort/api';
    }

    // 3. Local desktop (Windows, macOS, Linux), Web, and iOS simulator use localhost
    return 'http://localhost:$_definedPort/api';
  }

  static String _trimTrailingSlash(String url) {
    if (url.endsWith('/')) {
      return url.substring(0, url.length - 1);
    }
    return url;
  }
}

