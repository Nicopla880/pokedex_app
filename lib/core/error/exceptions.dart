/// Excepciones de la capa de datos. El repositorio las traduce a `Failure`.
sealed class AppException implements Exception {
  const AppException([this.message]);

  final String? message;

  @override
  String toString() => 'AppException(${message ?? ''})';
}

/// Sin conexión, timeout o fallo de transporte.
final class NetworkException extends AppException {
  const NetworkException([super.message]);
}

/// Respuesta HTTP de error (distinta de 404) o payload inválido.
final class ServerException extends AppException {
  const ServerException({this.statusCode, String? message}) : super(message);

  final int? statusCode;

  @override
  String toString() => 'ServerException($statusCode, ${message ?? ''})';
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message]);
}

final class CacheException extends AppException {
  const CacheException([super.message]);
}
