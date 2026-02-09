import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? _buildDio();

  final Dio _dio;

  Dio get dio => _dio;

  static Dio _buildDio() {
    final options = BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
      validateStatus: (status) =>
          status != null && status >= 200 && status < 300,
    );

    final dio = Dio(options);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            debugPrint(
              'HTTP ${options.method} ${options.baseUrl}${options.path}',
            );
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final status = error.response?.statusCode;
          final msg = error.response?.data is Map<String, dynamic>
              ? (error.response?.data['detail']?.toString() ??
                    error.message ??
                    'Error de red')
              : (error.message ?? 'Error de red');
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: error.type,
              error: ApiException(msg, statusCode: status),
            ),
          );
        },
      ),
    );

    return dio;
  }
}
