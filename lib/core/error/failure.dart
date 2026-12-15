import 'package:equatable/equatable.dart';

/// Domain errors. The presentation layer only knows these types,
/// never Dio/Hive exceptions.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// No connection or timeout, and no cached data available.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

/// Unexpected server response (4xx/5xx or invalid payload).
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error']);
}

/// Resource not found (404).
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found']);
}

/// Error reading/writing the local cache.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage error']);
}
