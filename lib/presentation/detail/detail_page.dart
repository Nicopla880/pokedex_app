import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_state.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_content.dart';
import 'package:pokedex_app/presentation/router/app_router.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = GetIt.I<DetailCubit>();
        unawaited(cubit.load(id));
        return cubit;
      },
      child: DetailView(id: id),
    );
  }
}

class DetailView extends StatelessWidget {
  const DetailView({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
        title: BlocBuilder<DetailCubit, DetailState>(
          builder: (context, state) => Text(state.title(id)),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<DetailCubit, DetailState>(
          builder: (context, state) {
            final detail = state.detail;
            switch (state.status) {
              case DetailStatus.initial:
              case DetailStatus.loading:
                return const AppLoader();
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
