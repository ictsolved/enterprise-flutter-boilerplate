import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dio_client.dart';
import 'connectivity_provider.dart';

/// Provider for Dio client instance
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

/// Provider for Dio instance
final dioProvider = Provider<Dio>((ref) {
  return ref.watch(dioClientProvider).dio;
});

/// Provider for global network manager
final networkManagerProvider = Provider<NetworkManager>((ref) {
  return NetworkManager(ref);
});

/// Global network manager with loading state and connectivity handling
class NetworkManager {
  final Ref _ref;
  final DioClient _dioClient;
  final Map<String, CancelToken> _activeRequests = {};

  NetworkManager(this._ref) : _dioClient = _ref.read(dioClientProvider);

  /// Make a GET request with global loading
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    T Function(dynamic data)? parser,
  }) async {
    return _makeRequest(
      'GET',
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
      parser: parser,
    );
  }

  /// Make a POST request with global loading
  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    T Function(dynamic data)? parser,
  }) async {
    return _makeRequest(
      'POST',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      parser: parser,
    );
  }

  /// Make a PUT request with global loading
  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    T Function(dynamic data)? parser,
  }) async {
    return _makeRequest(
      'PUT',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      parser: parser,
    );
  }

  /// Make a DELETE request with global loading
  Future<T> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic data)? parser,
  }) async {
    return _makeRequest(
      'DELETE',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      parser: parser,
    );
  }

  /// Make a request with global loading and connectivity handling
  Future<T> _makeRequest<T>(
    String method,
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    T Function(dynamic data)? parser,
  }) async {
    // Check connectivity
    final isOnline = _ref.read(isOnlineProvider);
    if (!isOnline) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        type: DioExceptionType.unknown,
        error:
            'No internet connection. Please check your connection and try again.',
      );
    }

    // Create cancel token if not provided
    final requestCancelToken = cancelToken ?? CancelToken();
    final requestId =
        '${method}_${path}_${DateTime.now().millisecondsSinceEpoch}';
    _activeRequests[requestId] = requestCancelToken;

    try {
      final response = await _dioClient.dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: (options ?? Options()).copyWith(method: method),
        cancelToken: requestCancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      // Parse response if parser provided
      if (parser != null) {
        return parser(response.data);
      }

      return response.data as T;
    } finally {
      _activeRequests.remove(requestId);
    }
  }

  /// Cancel all active requests
  void cancelAllRequests() {
    for (final token in _activeRequests.values) {
      if (!token.isCancelled) {
        token.cancel('Request cancelled by user');
      }
    }
    _activeRequests.clear();
  }

  /// Cancel specific request
  void cancelRequest(String requestId) {
    final token = _activeRequests[requestId];
    if (token != null && !token.isCancelled) {
      token.cancel('Request cancelled');
      _activeRequests.remove(requestId);
    }
  }

  /// Auth token management
  Future<void> setAuthToken(String token) async {
    await _dioClient.setAuthToken(token);
  }

  Future<void> setRefreshToken(String token) async {
    await _dioClient.setRefreshToken(token);
  }

  Future<String?> getAuthToken() async {
    return await _dioClient.getAuthToken();
  }

  Future<String?> getRefreshToken() async {
    return await _dioClient.getRefreshToken();
  }

  Future<void> clearTokens() async {
    await _dioClient.clearTokens();
  }
}
