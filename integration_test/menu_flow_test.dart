import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/core/routing/router.dart';
import 'package:sloykabakery/core/themes/theme.dart';
import 'package:sloykabakery/features/cafes/data/repositories/cafe_repo.dart';
import 'package:sloykabakery/features/cafes/presentation/providers/cafes_repo_provider.dart';
import 'package:sloykabakery/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:sloykabakery/features/menu/data/repositories/menu_data_repo.dart';
import 'package:sloykabakery/features/menu/presentation/providers/menu_data_repo_provider.dart';
import 'package:sloykabakery/features/menu/presentation/widgets/product_item.dart';
import '../testing/fakes/mock_menu_data_repo.dart';
import '../testing/models/test_exceptions.dart';
import '../testing/models/test_menu_data.dart';
import '../testing/vitrine_test_support.dart';

class _MockCafeRepo extends Mock implements CafeRepo {}

Future<void> _pumpApp(WidgetTester tester, MenuDataRepo repo) async {
  final router = createRouter();
  final cafes = _MockCafeRepo();
  when(() => cafes.getCafes()).thenAnswer((_) async => []);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        menuDataRepoProvider.overrideWithValue(repo),
        favoritesRepoProvider.overrideWithValue(MemoryFavoritesRepo()),
        // Override the repository so the real AsyncNotifier is exercised too.
        cafesRepoProvider.overrideWithValue(cafes),
      ],
      child: MaterialApp.router(theme: appTheme(), routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerMenuFlowTests();
}

// The same flows can also run in the widget-test runner without a mobile device.
void registerMenuFlowTests() {
  testWidgets('guest sees home screen', (tester) async {
    final repo = MockMenuDataRepo();
    when(
      () => repo.getMenuData(),
    ).thenAnswer((_) async => createTestMenuData());
    await _pumpApp(tester, repo);
    expect(find.text('ВКУСНО ЖИТЬ В СВОЁМ РИТМЕ'), findsOneWidget);
    expect(find.text('Слой за\nслоем.'), findsOneWidget);
    expect(find.text('Каждый день.'), findsOneWidget);
  });

  testWidgets('guest goes to the menu screen', (tester) async {
    final repo = MockMenuDataRepo();
    when(
      () => repo.getMenuData(),
    ).thenAnswer((_) async => createTestMenuData());
    await _pumpApp(tester, repo);
    await tester.tap(find.text('Меню'));
    await tester.pumpAndSettle();
    expect(find.text('Десерты'), findsAtLeastNWidgets(1));
    expect(find.text('Тирамису'), findsOneWidget);
  });

  testWidgets('no internet and no cache shows an error and allows retry', (
    tester,
  ) async {
    final repo = MockMenuDataRepo();
    when(() => repo.getMenuData()).thenThrow(createTestNoInternetException());
    await _pumpApp(tester, repo);
    await tester.tap(find.text('Меню'));
    await tester.pumpAndSettle();
    expect(find.text('Меню пока недоступно'), findsOneWidget);
    when(
      () => repo.getMenuData(),
    ).thenAnswer((_) async => createTestMenuData());
    await tester.ensureVisible(find.text('Повторить'));
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Тирамису'), findsOneWidget);
    expect(find.text('Меню пока недоступно'), findsNothing);
  });

  testWidgets('a saved dish appears in favorites with its full price', (
    tester,
  ) async {
    final repo = MockMenuDataRepo();
    when(
      () => repo.getMenuData(),
    ).thenAnswer((_) async => createTestMenuData());
    await _pumpApp(tester, repo);
    await tester.tap(find.text('Меню'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Добавить в избранное'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить в избранное'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Избранное'));
    await tester.pumpAndSettle();
    final card = find.byType(ProductItem);
    expect(card, findsOneWidget);
    final price = find.descendant(of: card, matching: find.text('100 ₽'));
    await tester.ensureVisible(price);
    await tester.pumpAndSettle();
    expect(price, findsOneWidget);
    // A rounded Material around the whole card used to cut the first digit.
    final materials = find.ancestor(of: price, matching: find.byType(Material));
    for (final element in materials.evaluate()) {
      expect((element.widget as Material).clipBehavior, Clip.none);
    }
    expect(tester.takeException(), isNull);
  });
}
