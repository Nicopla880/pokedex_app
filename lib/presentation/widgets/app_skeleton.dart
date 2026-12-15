import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

/// Applies one shimmer sweep to a whole skeleton subtree.
///
/// Children should be built from [AppSkeletonBox] (opaque shapes): the shimmer
/// gradient is painted over their pixels. With reduced motion the child is
/// shown as is, without any animation.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({required this.child, super.key});

  final Widget child;

  /// Resting color of skeleton shapes, derived from the theme (light/dark).
  static Color baseColor(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHighest;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return Shimmer.fromColors(
      baseColor: baseColor(context),
      highlightColor: Theme.of(context).colorScheme.surface,
      child: child,
    );
  }
}

/// Rounded placeholder block. Expands to its parent when no size is given.
class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({this.width, this.height, this.radius = 12, super.key});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppSkeleton.baseColor(context),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
