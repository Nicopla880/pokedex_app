import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pokemon_grid.dart';
import 'package:pokedex_app/presentation/router/app_router.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Pure consumer of the [PokedexCubit] provided above it (see the router).
class PokedexPage extends StatelessWidget {
  const PokedexPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => unawaited(context.read<PokedexCubit>().refresh()),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<PokedexCubit, PokedexState>(
          builder: (context, state) {
            final cubit = context.read<PokedexCubit>();
            switch (state.status) {
              case PokedexStatus.initial:
              case PokedexStatus.loading:
                return const AppLoader();
              case PokedexStatus.failure:
                return AppErrorView(
                  message: state.errorMessage ?? 'Something went wrong',
                  onRetry: cubit.retry,
                );
              case PokedexStatus.success:
              case PokedexStatus.loadingMore:
                if (state.isEmpty) {
                  return const AppEmptyView(message: 'No Pokémon found');
                }
                return Column(
                  children: [
                    if (state.fromCache) const OfflineBanner(),
                    Expanded(
                      child: PokemonGrid(
                        state: state,
                        onLoadMore: cubit.loadMore,
                        onRefresh: cubit.refresh,
                        onRetry: cubit.retry,
                        onTap: (p) => context.push(AppRoutes.detailPath(p.id)),
                      ),
                    ),
                  ],
                );
            }
          },
        ),
      ),
    );
  }
}
