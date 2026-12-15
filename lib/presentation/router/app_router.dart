import 'package:go_router/go_router.dart';
import 'package:pokedex_app/presentation/detail/detail_page.dart';
import 'package:pokedex_app/presentation/pokedex/pokedex_page.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String detail = '/pokemon/:id';

  static String detailPath(int id) => '/pokemon/$id';
}

GoRouter buildRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const PokedexPage(),
      ),
      GoRoute(
        path: AppRoutes.detail,
        builder: (context, state) =>
            DetailPage(id: int.parse(state.pathParameters['id']!)),
      ),
    ],
  );
}
