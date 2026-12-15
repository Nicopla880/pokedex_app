import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_state.dart';

class DetailCubit extends Cubit<DetailState> {
  DetailCubit(this._getPokemonDetail) : super(const DetailState());

  final UseCase<PokemonDetail, int> _getPokemonDetail;
  int? _id;

  Future<void> load(int id) async {
    _id = id;
    emit(const DetailState(status: DetailStatus.loading));
    final result = await _getPokemonDetail(id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        DetailState(
          status: DetailStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (detail) =>
          emit(DetailState(status: DetailStatus.success, detail: detail)),
    );
  }

  Future<void> retry() async {
    final id = _id;
    if (id != null) await load(id);
  }
}
