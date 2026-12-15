import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/theme/app_radius.dart';

/// Big Pokémon image on a soft gradient tinted with the primary type color.
class DetailImage extends StatelessWidget {
  const DetailImage({
    required this.id,
    required this.imageUrl,
    required this.height,
    required this.tint,
    super.key,
  });

  final int id;
  final String imageUrl;
  final double height;
  final Color tint;

  /// Key of the tinted background, for tests.
  static const tintKey = ValueKey<String>('detail-image-tint');

  @override
  Widget build(BuildContext context) {
    // Alpha-based so it blends with the surface in both light and dark mode.
    return DecoratedBox(
      key: tintKey,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tint.withValues(alpha: 0.40), tint.withValues(alpha: 0.08)],
        ),
      ),
      child: SizedBox(
        height: height,
        child: Hero(
          tag: 'pokemon-$id',
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            placeholder: (_, _) =>
                const Center(child: CircularProgressIndicator()),
            errorWidget: (_, _, _) =>
                const Icon(Icons.catching_pokemon, size: 96),
          ),
        ),
      ),
    );
  }
}
