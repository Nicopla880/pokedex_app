import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/widgets/responsive/breakpoints.dart';

/// Fades the bottom edge of a vertical scrollable into the page background
/// while there is more content below.
///
/// The fade disappears at the end of the scroll and when nothing scrolls. It
/// is skipped on desktop widths, where scrollbars and hover already signal
/// more content. Uses a plain gradient (no `ShaderMask`), so it adds no
/// offscreen layer to the scrolling content.
class ScrollFade extends StatefulWidget {
  const ScrollFade({required this.child, this.height = 40, super.key});

  final Widget child;
  final double height;

  /// Key of the fade overlay, for tests.
  static const overlayKey = ValueKey<String>('scroll-fade-overlay');

  @override
  State<ScrollFade> createState() => _ScrollFadeState();
}

class _ScrollFadeState extends State<ScrollFade> {
  final _hasMoreBelow = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _hasMoreBelow.dispose();
    super.dispose();
  }

  void _update(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return;
    _hasMoreBelow.value = metrics.extentAfter > 1;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        screenSizeFor(MediaQuery.sizeOf(context).width) == ScreenSize.desktop;
    if (isDesktop) return widget.child;

    final background = Theme.of(context).scaffoldBackgroundColor;
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (n) {
            _update(n.metrics, n.depth);
            return false;
          },
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (n) {
              _update(n.metrics, n.depth);
              return false;
            },
            child: widget.child,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: widget.height,
          child: IgnorePointer(
            child: ValueListenableBuilder<bool>(
              valueListenable: _hasMoreBelow,
              builder: (context, hasMore, child) => AnimatedOpacity(
                key: ScrollFade.overlayKey,
                opacity: hasMore ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: child,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [background.withValues(alpha: 0), background],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
