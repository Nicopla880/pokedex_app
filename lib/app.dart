import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/router/app_router.dart';
import 'package:pokedex_app/presentation/theme/app_theme.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class PokedexApp extends StatefulWidget {
  const PokedexApp({super.key});

  @override
  State<PokedexApp> createState() => _PokedexAppState();
}

class _PokedexAppState extends State<PokedexApp> {
  // The router is created only once so navigation is not lost on rebuilds.
  final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pokédex',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: _router,
      // The whole app ignores the OS text scale (see FixedTextScale).
      builder: (context, child) =>
          FixedTextScale(child: child ?? const SizedBox.shrink()),
    );
  }
}
