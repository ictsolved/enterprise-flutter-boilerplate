import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Dio client configuration with interceptors
class DioClient {
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';

  late final Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  DioClient() {
    _dio = Dio(_createBaseOptions());

    // Add interceptors
    _dio.interceptors.addAll([
      _AuthInterceptor(_secureStorage),
      _ConnectivityInterceptor(),
      _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);
  }

  BaseOptions _createBaseOptions() {
    return BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://jsonplaceholder.typicode.com',
      ),
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Dio get dio => _dio;

  // Auth token management
  Future<void> setAuthToken(String token) async {
    await _secureStorage.write(key: _authTokenKey, value: token);
  }

  Future<void> setRefreshToken(String token) async {
    await _secureStorage.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getAuthToken() async {
    return await _secureStorage.read(key: _authTokenKey);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: _authTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
  }
}

/// Authentication interceptor
class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _secureStorage;

  _AuthInterceptor(this._secureStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(key: 'auth_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // Token expired, try to refresh
      try {
        final refreshToken = await _secureStorage.read(key: 'refresh_token');
        if (refreshToken != null) {
          // TODO: Implement token refresh logic
          // final newToken = await _refreshToken(refreshToken);
          // if (newToken != null) {
          //   await _secureStorage.write(key: 'auth_token', value: newToken);
          //   // Retry the original request with new token
          //   final opts = err.requestOptions;
          //   opts.headers['Authorization'] = 'Bearer $newToken';
          //   final response = await Dio().fetch(opts);
          //   return handler.resolve(response);
          // }
        }
      } catch (e) {
        // Refresh failed, clear tokens
        await _secureStorage.deleteAll();
      }
    }
    handler.next(err);
  }
}

/// Connectivity interceptor
class _ConnectivityInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isEmpty || result[0].rawAddress.isEmpty) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: 'No internet connection',
        );
      }
    } on SocketException catch (_) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.unknown,
        error: 'No internet connection',
      );
    }
    handler.next(options);
  }
}

/// Logging interceptor
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('🌐 REQUEST: ${options.method} ${options.uri}');
      print('Headers: ${options.headers}');
      if (options.data != null) {
        print('Data: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print(
        '✅ RESPONSE: ${response.statusCode} ${response.requestOptions.uri}',
      );
      print('Data: ${response.data}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('❌ ERROR: ${err.type} ${err.requestOptions.uri}');
      print('Message: ${err.message}');
      if (err.response != null) {
        print('Response: ${err.response?.data}');
      }
    }
    handler.next(err);
  }
}

/// Error interceptor
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          error: 'Connection timeout. Please try again.',
        );

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final message = _getErrorMessage(statusCode, err.response?.data);
        throw DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          error: message,
        );

      case DioExceptionType.cancel:
        throw DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          error: 'Request cancelled',
        );

      default:
        throw DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          error: 'Something went wrong. Please try again.',
        );
    }
  }

  String _getErrorMessage(int? statusCode, dynamic data) {
    switch (statusCode) {
      case 400:
        return data?['message'] ?? 'Bad request';
      case 401:
        return 'Unauthorized access';
      case 403:
        return 'Forbidden access';
      case 404:
        return 'Resource not found';
      case 422:
        return data?['message'] ?? 'Validation failed';
      case 500:
        return 'Internal server error';
      default:
        return 'Something went wrong';
    }
  }
}
