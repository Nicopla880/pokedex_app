import 'package:equatable/equatable.dart';

/// Errores del dominio. La capa de presentación solo conoce estos tipos,
/// nunca excepciones de Dio/Hive.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Sin conexión o timeout y sin datos cacheados disponibles.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión a internet']);
}

/// Respuesta inesperada del servidor (4xx/5xx o payload inválido).
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error del servidor']);
}

/// Recurso inexistente (404).
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'No encontrado']);
}

/// Error al leer/escribir la caché local.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Error de almacenamiento local']);
}
