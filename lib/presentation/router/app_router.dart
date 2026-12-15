import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex_app/di/injector.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/detail_page.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/pokedex_page.dart';
import 'package:pokedex_app/presentation/router/not_found_page.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String detail = '/pokemon/:id';

  static String detailPath(int id) => '/pokemon/$id';
}

GoRouter buildRouter() {
  // Without this, `context.push` leaves the browser URL untouched on web, so
  // the address bar would never show `/pokemon/25` and could not be reloaded.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => BlocProvider(
          create: (_) {
            final cubit = sl<PokedexCubit>();
            unawaited(cubit.loadInitial());
            return cubit;
          },
          child: const PokedexPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.detail,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) {
            return const NotFoundPage(message: 'That Pokémon does not exist.');
          }
          return BlocProvider(
            create: (_) {
              final cubit = sl<DetailCubit>();
              unawaited(cubit.load(id));
              return cubit;
            },
            child: DetailPage(
              id: id,
              name: state.extra is String ? state.extra! as String : null,
            ),
          );
        },
      ),
    ],
  );
}
