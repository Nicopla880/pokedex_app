import 'package:go_router/go_router.dart';
import 'package:pokedex_app/presentation/detail/detail_page.dart';
import 'package:pokedex_app/presentation/pokedex/pokedex_page.dart';
import 'package:pokedex_app/presentation/router/not_found_page.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String detail = '/pokemon/:id';

  static String detailPath(int id) => '/pokemon/$id';
}

GoRouter buildRouter() {
  return GoRouter(
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const PokedexPage(),
      ),
      GoRoute(
        path: AppRoutes.detail,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) {
            return const NotFoundPage(message: 'That Pokémon does not exist.');
          }
          return DetailPage(id: id);
        },
      ),
    ],
  );
}
