import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_state.dart';
import 'package:pokedex_app/presentation/detail/detail_page.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_header.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_image.dart';
import 'package:pokedex_app/presentation/detail/widgets/detail_skeleton.dart';
import 'package:pokedex_app/presentation/theme/app_colors.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class _MockDetailCubit extends MockCubit<DetailState> implements DetailCubit;

PokemonDetail _detail({bool fromCache = false}) => PokemonDetail(
  id: 25,
  name: 'pikachu',
  imageUrl: '',
  heightDm: 4,
  weightHg: 60,
  types: const ['electric'],
  abilities: const ['static'],
  stats: const [
    PokemonStat(name: 'hp', value: 35),
    PokemonStat(name: 'special-attack', value: 50),
  ],
  fromCache: fromCache,
);

void main() {
  late _MockDetailCubit cubit;

  setUp(() => cubit = _MockDetailCubit());

  Future<void> pump(
    WidgetTester tester,
    DetailState state, {
    String? name,
  }) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<DetailCubit>.value(
          value: cubit,
          child: DetailPage(id: 25, name: name),
        ),
      ),
    );
  }

  testWidgets('loading shows skeleton and number title', (tester) async {
    await pump(tester, const DetailState(status: DetailStatus.loading));
    expect(find.byType(DetailSkeleton), findsOneWidget);
    expect(find.byType(AppLoader), findsNothing);
    expect(find.text('#025'), findsOneWidget);
  });

  testWidgets('shows the name from the list while loading', (tester) async {
    await pump(
      tester,
      const DetailState(status: DetailStatus.loading),
      name: 'pikachu',
    );
    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('#025'), findsNothing);
  });

  testWidgets('failure shows message and retry calls cubit', (tester) async {
    when(() => cubit.retry()).thenAnswer((_) async {});
    await pump(
      tester,
      const DetailState(status: DetailStatus.failure, errorMessage: 'Boom'),
    );
    expect(find.text('Boom'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => cubit.retry()).called(1);
  });

  testWidgets('success shows name, types and readable stat labels', (
    tester,
  ) async {
    await pump(
      tester,
      DetailState(status: DetailStatus.success, detail: _detail()),
    );
    expect(find.text('Pikachu'), findsWidgets);
    expect(find.text('HP'), findsOneWidget);
    expect(find.text('Special Attack'), findsOneWidget);
    expect(find.text('special-attack'), findsNothing);
    expect(find.byType(PokemonTypeChip), findsOneWidget);
    expect(find.byType(OfflineBanner), findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('success is tinted with the primary type color', (tester) async {
    await pump(
      tester,
      DetailState(status: DetailStatus.success, detail: _detail()),
    );
    final image = tester.widget<DecoratedBox>(find.byKey(DetailImage.tintKey));
    final gradient =
        (image.decoration as BoxDecoration).gradient! as LinearGradient;
    final base = AppColors.typeColor('electric');
    expect(
      gradient.colors.first.toARGB32() & 0xFFFFFF,
      base.toARGB32() & 0xFFFFFF,
    );
    expect(gradient.colors.first.a, greaterThan(gradient.colors.last.a));
    final header = tester.widget<DecoratedBox>(
      find.byKey(DetailHeader.tintKey),
    );
    expect(
      (header.decoration as BoxDecoration).color!.toARGB32() & 0xFFFFFF,
      base.toARGB32() & 0xFFFFFF,
    );
    expect(find.byType(Hero), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('no types falls back to the neutral tint, in two columns', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final d = _detail();
    await pump(
      tester,
      DetailState(
        status: DetailStatus.success,
        detail: PokemonDetail(
          id: d.id,
          name: d.name,
          imageUrl: '',
          heightDm: 1,
          weightHg: 1,
          types: const [],
          abilities: const [],
          stats: const [],
        ),
      ),
    );
    final image = tester.widget<DecoratedBox>(find.byKey(DetailImage.tintKey));
    final gradient =
        (image.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(
      gradient.colors.first.toARGB32() & 0xFFFFFF,
      AppColors.fallbackType.toARGB32() & 0xFFFFFF,
    );
  });

  testWidgets('stat bars fill from zero to their value', (tester) async {
    await pump(
      tester,
      DetailState(status: DetailStatus.success, detail: _detail()),
    );
    double value() => tester
        .widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator).first,
        )
        .value!;
    expect(value(), 0);
    await tester.pump(const Duration(milliseconds: 300));
    expect(value(), inInclusiveRange(0.01, 35 / 255 - 0.001));
    await tester.pump(const Duration(seconds: 1));
    expect(value(), closeTo(35 / 255, 1e-6));
  });

  testWidgets('reduced motion shows stat bars filled immediately', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(DetailState(status: DetailStatus.success, detail: _detail()));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: BlocProvider<DetailCubit>.value(
          value: cubit,
          child: const DetailPage(id: 25),
        ),
      ),
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator).first,
          )
          .value,
      closeTo(35 / 255, 1e-6),
    );
  });

  testWidgets('shows offline banner when fromCache', (tester) async {
    await pump(
      tester,
      DetailState(
        status: DetailStatus.success,
        detail: _detail(fromCache: true),
      ),
    );
    expect(find.byType(OfflineBanner), findsOneWidget);
  });
}
