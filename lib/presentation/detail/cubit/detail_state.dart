import 'package:equatable/equatable.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/formatters/pokemon_formatters.dart';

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

  /// App bar title: the capitalized name once loaded, else "#025".
  String title(int fallbackId) {
    final d = detail;
    if (status == DetailStatus.success && d != null && d.name.isNotEmpty) {
      return formatPokemonName(d.name);
    }
    return formatPokemonNumber(fallbackId);
  }

  @override
  List<Object?> get props => [status, detail, errorMessage];
}
