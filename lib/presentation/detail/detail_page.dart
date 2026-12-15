import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_state.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_content.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_skeleton.dart';
import 'package:pokedex_app/presentation/router/app_router.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Pure consumer of the [DetailCubit] provided above it (see the router).
class DetailPage extends StatelessWidget {
  const DetailPage({required this.id, this.name, super.key});

  final int id;

  /// Name known from the list, shown in the app bar before the detail loads.
  final String? name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
        title: BlocBuilder<DetailCubit, DetailState>(
          builder: (context, state) =>
              Text(state.title(id, fallbackName: name)),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<DetailCubit, DetailState>(
          builder: (context, state) {
            final detail = state.detail;
            switch (state.status) {
              case DetailStatus.initial:
              case DetailStatus.loading:
                return const DetailSkeleton();
              case DetailStatus.failure:
                return AppErrorView(
                  message: state.errorMessage ?? 'Something went wrong',
                  onRetry: context.read<DetailCubit>().retry,
                );
              case DetailStatus.success:
                if (detail == null) {
                  return const AppEmptyView(message: 'No data');
                }
                return Column(
                  children: [
                    if (detail.fromCache) const OfflineBanner(),
                    Expanded(child: DetailContent(detail: detail)),
                  ],
                );
            }
          },
        ),
      ),
    );
  }
}
