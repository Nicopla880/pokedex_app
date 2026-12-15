import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';

class PaginationFooter extends StatelessWidget {
  const PaginationFooter({
    required this.isLoading,
    required this.onRetry,
    this.error,
    super.key,
  });

  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      );
    }
    return const SizedBox(height: AppSpacing.lg);
  }
}
