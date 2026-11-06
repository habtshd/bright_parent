/// Application network status indicator
enum NetworkState {
  idle,
  loading,
  success,
  noInternet,
  timeout,
  serverUnavailable,
  unauthorized,
  error;

  bool get isLoading => this == NetworkState.loading;
  bool get isSuccess => this == NetworkState.success;
  bool get hasError =>
      this == NetworkState.noInternet ||
      this == NetworkState.timeout ||
      this == NetworkState.serverUnavailable ||
      this == NetworkState.unauthorized ||
      this == NetworkState.error;
}

/// Categorized API error types for granular handling and UI states
enum ApiErrorType {
  none,
  noInternet,
  timeout,
  serverUnavailable,
  unauthorized,
  forbidden,
  notFound,
  badRequest,
  formatError,
  unknown;

  /// User-safe English default message for each error type
  String get userSafeMessage {
    switch (this) {
      case ApiErrorType.noInternet:
        return 'No internet connection. Please check your network and try again.';
      case ApiErrorType.timeout:
        return 'Connection timed out. The server took too long to respond.';
      case ApiErrorType.serverUnavailable:
        return 'The server is temporarily unavailable. Please try again shortly.';
      case ApiErrorType.unauthorized:
        return 'Session expired or invalid credentials. Please log in again.';
      case ApiErrorType.forbidden:
        return 'You do not have permission to access this clinical information.';
      case ApiErrorType.notFound:
        return 'The requested record was not found.';
      case ApiErrorType.badRequest:
        return 'The request could not be processed. Please check your input.';
      case ApiErrorType.formatError:
        return 'Received an unexpected response from the server.';
      case ApiErrorType.unknown:
      case ApiErrorType.none:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  /// User-safe Amharic message for localization
  String get amharicMessage {
    switch (this) {
      case ApiErrorType.noInternet:
        return 'የኢንተርኔት ግንኙነት የለም። እባክዎ መስመርዎን ያረጋግጡ።';
      case ApiErrorType.timeout:
        return 'የግንኙነት ጊዜ አልቋል። እባክዎ እንደገና ይሞክሩ።';
      case ApiErrorType.serverUnavailable:
        return 'አገልጋዩ ለጊዜው አይሰራም። እባክዎ ከጥቂት ደቂቃዎች በኋላ ይሞክሩ።';
      case ApiErrorType.unauthorized:
        return 'የይለፍ ቃል ተሳስቷል ወይም ክፍለ-ጊዜው አልቋል። እባክዎ እንደገና ይግቡ።';
      case ApiErrorType.forbidden:
        return 'ይህን መረጃ ለማየት ፈቃድ የለዎትም።';
      case ApiErrorType.notFound:
        return 'የተፈለገው መረጃ አልተገኘም።';
      case ApiErrorType.badRequest:
        return 'የተላከው መረጃ ስህተት አለበት።';
      case ApiErrorType.formatError:
      case ApiErrorType.unknown:
      case ApiErrorType.none:
        return 'ያልተጠበቀ ስህተት አጋጥሟል። እባክዎ እንደገና ይሞክሩ።';
    }
  }
}

/// Standardized immutable API result container
class ApiResult<T> {
  final bool isSuccess;
  final T? data;
  final String? errorMessage;
  final ApiErrorType errorType;
  final int? statusCode;

  const ApiResult._({
    required this.isSuccess,
    this.data,
    this.errorMessage,
    this.errorType = ApiErrorType.none,
    this.statusCode,
  });

  /// Successful response with parsed data
  factory ApiResult.success(T data, {int? statusCode, String? message}) {
    return ApiResult._(
      isSuccess: true,
      data: data,
      statusCode: statusCode ?? 200,
      errorMessage: message,
      errorType: ApiErrorType.none,
    );
  }

  /// Failed response with categorized error
  factory ApiResult.failure({
    required ApiErrorType errorType,
    String? message,
    int? statusCode,
  }) {
    return ApiResult._(
      isSuccess: false,
      data: null,
      errorMessage: message ?? errorType.userSafeMessage,
      errorType: errorType,
      statusCode: statusCode,
    );
  }

  bool get isFailure => !isSuccess;
}
