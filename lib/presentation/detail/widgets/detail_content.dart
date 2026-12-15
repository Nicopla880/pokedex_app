import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_header.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_image.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_info.dart';
import 'package:pokedex_app/presentation/theme/app_colors.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Whether the detail screen uses the two-column layout.
bool useWideDetailLayout(BuildContext context, ScreenSize size) =>
    size != ScreenSize.mobile ||
    MediaQuery.orientationOf(context) == Orientation.landscape &&
        MediaQuery.sizeOf(context).width >= 600;

/// Single column on portrait mobile; two columns on desktop or wide landscape.
class DetailContent extends StatelessWidget {
  const DetailContent({required this.detail, super.key});

  final PokemonDetail detail;

  /// Primary type color (grey when the Pokémon has no types).
  static Color tintFor(PokemonDetail d) =>
      AppColors.typeColor(d.types.isEmpty ? '' : d.types.first);

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, size) {
        final wide = useWideDetailLayout(context, size);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: wide ? _TwoColumns(detail: detail) : _OneColumn(detail),
          ),
        );
      },
    );
  }
}

class _OneColumn extends StatelessWidget {
  const _OneColumn(this.detail);

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    return ScrollFade(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          DetailImage(
            id: detail.id,
            imageUrl: detail.imageUrl,
            height: 260,
            tint: DetailContent.tintFor(detail),
          ),
          const SizedBox(height: AppSpacing.md),
          DetailHeader(detail: detail, tint: DetailContent.tintFor(detail)),
          const SizedBox(height: AppSpacing.lg),
          DetailInfo(detail: detail),
        ],
      ),
    );
  }
}

class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ScrollFade(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                DetailImage(
                  id: detail.id,
                  imageUrl: detail.imageUrl,
                  height: 320,
                  tint: DetailContent.tintFor(detail),
                ),
                const SizedBox(height: AppSpacing.md),
                DetailHeader(
                  detail: detail,
                  tint: DetailContent.tintFor(detail),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ScrollFade(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [DetailInfo(detail: detail)],
            ),
          ),
        ),
      ],
    );
  }
}
