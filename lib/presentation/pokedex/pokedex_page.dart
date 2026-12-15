import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pokemon_grid.dart';
import 'package:pokedex_app/presentation/router/app_router.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';
import 'package:pokedex_app/presentation/search/widgets/search_app_bar_title.dart';
import 'package:pokedex_app/presentation/search/widgets/search_results_view.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Consumer of the [PokedexCubit] and [SearchCubit] provided above it (see the
/// router). Only the search-mode UI state lives here.
class PokedexPage extends StatefulWidget {
  const PokedexPage({super.key});

  @override
  State<PokedexPage> createState() => _PokedexPageState();
}

class _PokedexPageState extends State<PokedexPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _openSearch() => setState(() => _searching = true);

  void _closeSearch() {
    if (!_searching) return;
    _controller.clear();
    _focusNode.unfocus();
    setState(() => _searching = false);
    context.read<SearchCubit>().clear();
  }

  void _clearText() {
    _controller.clear();
    context.read<SearchCubit>().onQueryChanged('');
    _focusNode.requestFocus();
  }

  void _openDetail(Pokemon p) {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(context.push<void>(AppRoutes.detailPath(p.id), extra: p.name));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _closeSearch,
        },
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !_searching,
            leading: _searching
                ? IconButton(
                    tooltip: 'Close search',
                    icon: const BackButtonIcon(),
                    onPressed: _closeSearch,
                  )
                : null,
            title: _searching
                ? SearchAppBarTitle(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: context.read<SearchCubit>().onQueryChanged,
                    onClear: _clearText,
                  )
                : const Text('Pokédex'),
            actions: [
              if (!_searching)
                IconButton(
                  tooltip: 'Search',
                  icon: const Icon(Icons.search),
                  onPressed: _openSearch,
                ),
            ],
          ),
          body: SafeArea(
            child: _searching
                ? ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (context, value, _) => value.text.trim().isEmpty
                        ? _buildList()
                        : SearchResultsView(onTap: _openDetail),
                  )
                : _buildList(),
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return BlocBuilder<PokedexCubit, PokedexState>(
      builder: (context, state) {
        final cubit = context.read<PokedexCubit>();
        switch (state.status) {
          case PokedexStatus.initial:
          case PokedexStatus.loading:
            return const PokemonGridSkeleton();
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
                    onTap: (p) =>
                        context.push(AppRoutes.detailPath(p.id), extra: p.name),
                  ),
                ),
              ],
            );
        }
      },
    );
  }
}
