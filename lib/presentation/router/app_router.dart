import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/di/injector.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/detail_page.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/pokedex_page.dart';
import 'package:pokedex_app/presentation/router/not_found_page.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String detail = '/pokemon/:id';

  static String detailPath(int id) => '/pokemon/$id';
}

/// Short fade + small upward slide. The [Hero] keeps flying because this is
/// still a regular page route. Skipped when the user prefers reduced motion.
Page<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondary, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

GoRouter buildRouter() {
  // Without this, `context.push` leaves the browser URL untouched on web, so
  // the address bar would never show `/pokemon/25` and could not be reloaded.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    errorPageBuilder: (context, state) =>
        _fadePage(state, const NotFoundPage()),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) {
                final cubit = sl<PokedexCubit>();
                unawaited(cubit.loadInitial());
                return cubit;
              },
            ),
            BlocProvider(create: (_) => sl<SearchCubit>()),
          ],
          child: const PokedexPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.detail,
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) {
            return _fadePage(
              state,
              const NotFoundPage(message: 'That Pokémon does not exist.'),
            );
          }
          return _fadePage(
            state,
            BlocProvider(
              create: (_) {
                final cubit = sl<DetailCubit>();
                unawaited(cubit.load(id));
                return cubit;
              },
              child: DetailPage(
                id: id,
                name: state.extra is String ? state.extra! as String : null,
              ),
            ),
          );
        },
      ),
    ],
  );
}
