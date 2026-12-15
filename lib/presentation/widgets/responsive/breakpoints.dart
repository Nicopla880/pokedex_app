import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
}

enum ScreenSize { mobile, tablet, desktop }

ScreenSize screenSizeFor(double width) {
  if (width >= Breakpoints.desktop) return ScreenSize.desktop;
  if (width >= Breakpoints.tablet) return ScreenSize.tablet;
  return ScreenSize.mobile;
}

/// Columnas de grilla: 2 (móvil), 3 (tablet), 4 (desktop), 5 (>= 1400).
int gridColumnsFor(double width) {
  if (width >= 1400) return 5;
  if (width >= Breakpoints.desktop) return 4;
  if (width >= Breakpoints.tablet) return 3;
  return 2;
}

class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, ScreenSize size) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          builder(context, screenSizeFor(constraints.maxWidth)),
    );
  }
}
