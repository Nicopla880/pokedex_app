import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/app.dart';
import 'package:pokedex_app/core/di/injector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const PokedexApp());
}
