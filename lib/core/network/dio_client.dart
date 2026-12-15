import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/network/api_client.dart';

/// Dio-backed [ApiClient].
///
/// This is the first translation layer: it maps every `DioException` (and
/// unexpected payload shapes) to an `AppException`. The repository later maps
/// `AppException` to `Failure`; nothing above this class sees Dio types.
class DioClient implements ApiClient {
  DioClient({Dio? dio}) : _dio = dio ?? _buildDefault();

  final Dio _dio;

  static Dio _buildDefault() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor());
    }
    return dio;
  }

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      throw ServerException(
        statusCode: response.statusCode,
        message: 'Response has an unexpected format',
      );
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  AppException _translate(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(e.message);
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 404) return const NotFoundException();
        return ServerException(statusCode: status, message: e.message);
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return ServerException(message: e.message);
    }
  }
}
