import 'package:fpdart/fpdart.dart';
import 'package:pokedex_app/core/error/failure.dart';

typedef Result<T> = Either<Failure, T>;

abstract interface class UseCase<T, P> {
  Future<Result<T>> call(P params);
}
