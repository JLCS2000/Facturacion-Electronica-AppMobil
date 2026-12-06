import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Single transport for the course API. Callers choose the credential explicitly.
class ApiClient {
  ApiClient({required String baseUrl, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
            ),
          );
  final Dio _dio;
  Future<void> Function(String token)? onUnauthorized;

  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    required String credential,
    bool authenticated = false,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          headers: {'Authorization': credential},
        ),
      );
      final body = response.data;
      if (body == null || (body is String && body.trim().isEmpty)) {
        return const <String, dynamic>{'ok': true};
      }
      if (body is! Map<String, dynamic>) {
        throw const ApiException(
          'La respuesta del servidor no tiene el formato esperado.',
        );
      }
      if (body['ok'] == false) {
        throw ApiException(
          body['error']?.toString() ?? 'La solicitud no pudo completarse.',
          statusCode: response.statusCode,
        );
      }
      return body;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 &&
          authenticated &&
          onUnauthorized != null) {
        await onUnauthorized!(credential);
      }
      final body = e.response?.data;
      final message = body is Map ? body['error']?.toString() : null;
      final delay =
          int.tryParse(e.response?.headers.value('retry-after') ?? '') ??
          (body is Map ? int.tryParse('${body['reintentar_en']}') : null);
      final status = e.response?.statusCode;
      throw ApiException(
        status == 429
            ? 'Demasiadas solicitudes. Espera ${delay == null ? 'un momento' : '$delay segundos'} antes de intentarlo de nuevo.'
            : (message ??
                  (status == 401
                      ? 'Credenciales incorrectas o sesión vencida.'
                      : 'No fue posible conectar con el servidor.')),
        statusCode: status,
        retryAfter: delay,
      );
    }
  }

  Future<List<int>> downloadBytes(
    String path, {
    required String credential,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Authorization': credential},
        ),
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException('No se recibieron datos del archivo PDF.');
      }
      return data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 && onUnauthorized != null) {
        await onUnauthorized!(credential);
      }
      final body = e.response?.data;
      final message = body is Map ? body['error']?.toString() : null;
      final delay =
          int.tryParse(e.response?.headers.value('retry-after') ?? '') ??
          (body is Map ? int.tryParse('${body['reintentar_en']}') : null);
      final status = e.response?.statusCode;
      throw ApiException(
        status == 429
            ? 'Demasiadas solicitudes. Espera ${delay == null ? 'un momento' : '$delay segundos'} antes de intentarlo de nuevo.'
            : (message ??
                  (status == 401
                      ? 'Credenciales incorrectas o sesión vencida.'
                      : 'No fue posible conectar con el servidor.')),
        statusCode: status,
        retryAfter: delay,
      );
    }
  }
}
