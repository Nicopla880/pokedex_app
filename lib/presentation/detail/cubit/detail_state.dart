import 'package:equatable/equatable.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';

enum DetailStatus { initial, loading, success, failure }

class DetailState extends Equatable {
  const DetailState({
    this.status = DetailStatus.initial,
    this.detail,
    this.errorMessage,
  });

  final DetailStatus status;
  final PokemonDetail? detail;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, detail, errorMessage];
}
