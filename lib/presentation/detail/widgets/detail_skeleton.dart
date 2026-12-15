import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_content.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Loading placeholder mirroring the detail layout (image, header, info).
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading details',
      liveRegion: true,
      child: ExcludeSemantics(
        child: ResponsiveBuilder(
          builder: (context, size) {
            final wide = useWideDetailLayout(context, size);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: AppSkeleton(
                  child: Padding(
                    padding: EdgeInsets.all(
                      wide ? AppSpacing.lg : AppSpacing.md,
                    ),
                    child: wide
                        ? const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _Visual(imageHeight: 320)),
                              SizedBox(width: AppSpacing.lg),
                              Expanded(child: _Info()),
                            ],
                          )
                        : const SingleChildScrollView(
                            physics: NeverScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                _Visual(imageHeight: 260),
                                SizedBox(height: AppSpacing.lg),
                                _Info(),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Visual extends StatelessWidget {
  const _Visual({required this.imageHeight});

  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppSkeletonBox(height: imageHeight, radius: 24),
        const SizedBox(height: AppSpacing.md),
        const AppSkeletonBox(width: 180, height: 32),
        const SizedBox(height: AppSpacing.sm),
        const AppSkeletonBox(width: 70, height: 20),
        const SizedBox(height: AppSpacing.sm),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppSkeletonBox(width: 80, height: 28, radius: 14),
            SizedBox(width: AppSpacing.sm),
            AppSkeletonBox(width: 80, height: 28, radius: 14),
          ],
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: AppSkeletonBox(height: 40)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: AppSkeletonBox(height: 40)),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        AppSkeletonBox(width: 100, height: 20),
        SizedBox(height: AppSpacing.sm),
        AppSkeletonBox(height: 32),
        SizedBox(height: AppSpacing.lg),
        AppSkeletonBox(width: 100, height: 20),
        SizedBox(height: AppSpacing.sm),
        AppSkeletonBox(height: 16),
        SizedBox(height: AppSpacing.md),
        AppSkeletonBox(height: 16),
        SizedBox(height: AppSpacing.md),
        AppSkeletonBox(height: 16),
        SizedBox(height: AppSpacing.md),
        AppSkeletonBox(height: 16),
      ],
    );
  }
}
