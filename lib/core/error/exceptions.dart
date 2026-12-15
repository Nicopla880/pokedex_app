/// Data layer exceptions.
///
/// Raised by `DioClient` (transport/HTTP errors) and the data sources
/// (payload/cache errors). The repository is the layer that translates them
/// into domain `Failure`s.
sealed class AppException implements Exception {
  const AppException([this.message]);

  final String? message;

  @override
  String toString() => 'AppException(${message ?? ''})';
}

/// No connection, timeout, or transport failure.
final class NetworkException extends AppException {
  const NetworkException([super.message]);
}

/// HTTP error response (other than 404) or invalid payload.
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
