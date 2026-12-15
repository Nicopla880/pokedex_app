import 'package:material_ui/material_ui.dart';

/// Makes [child] ignore the operating system text scale.
///
/// Product decision: the app layout (fixed-extent grid cards, stat rows) is
/// designed for the default font size, so the OS font size is ignored to avoid
/// overflow. This is an accessibility trade-off; it can later be replaced by
/// a clamp (e.g. `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`).
class FixedTextScale extends StatelessWidget {
  const FixedTextScale({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.withNoTextScaling(child: child);
}
