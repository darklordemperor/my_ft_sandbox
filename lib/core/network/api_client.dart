import 'package:dio/dio.dart';

import 'api_exception.dart';

class ApiClient {
  ApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://dummyjson.com',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {'Accept': 'application/json'},
            ),
          );

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      throw const ApiException('Unexpected response format from server.');
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Unexpected error while contacting server.');
    }
  }

  ApiException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(
          'Request timed out. Please try again.',
          statusCode: statusCode,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'No internet connection. Check your network and try again.',
        );
      case DioExceptionType.badResponse:
        final serverMessage = _extractServerMessage(error.response?.data);
        return ApiException(
          serverMessage ?? 'Server returned an error (${statusCode ?? 'unknown'}).',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Could not verify server certificate.');
      case DioExceptionType.unknown:
        return ApiException(
          error.message ?? 'Network error occurred.',
          statusCode: statusCode,
        );
    }
  }

  String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }
}
