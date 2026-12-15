import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class DetailImage extends StatelessWidget {
  const DetailImage({
    required this.id,
    required this.imageUrl,
    required this.height,
    super.key,
  });

  final int id;
  final String imageUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'pokemon-$id',
      child: SizedBox(
        height: height,
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.contain,
          placeholder: (_, _) =>
              const Center(child: CircularProgressIndicator()),
          errorWidget: (_, _, _) =>
              const Icon(Icons.catching_pokemon, size: 96),
        ),
      ),
    );
  }
}
