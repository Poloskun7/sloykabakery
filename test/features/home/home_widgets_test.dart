import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/features/menu/presentation/providers/menu_data_repo_provider.dart';
import 'package:sloykabakery/features/favorites/presentation/providers/favorites_provider.dart';

import '../../../testing/fakes/mock_menu_data_repo.dart';
import '../../../testing/models/test_menu_data.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sloykabakery/features/home/presentation/widgets/home_category_tiles.dart';
import 'package:sloykabakery/features/home/presentation/widgets/home_hero.dart';
import 'package:sloykabakery/features/menu/domain/category.dart';

import '../../../testing/models/test_product_item.dart';
import '../../../testing/vitrine_test_support.dart';

void main() {
  testWidgets('Tapping the featured dish opens its details', (tester) async {
    final product = TestProducts.testProduct();
    final menu = MockMenuDataRepo();
    when(() => menu.getMenuData())
        .thenAnswer((_) async => createTestMenuData());
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(child: HomeHero(featured: product)),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          menuDataRepoProvider.overrideWithValue(menu),
          favoritesRepoProvider.overrideWithValue(MemoryFavoritesRepo()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(product.name));
    await tester.tap(find.text(product.name));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text(product.name),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Breakfast shortcut passes the category ID to the menu', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: HomeCategoryTiles(
              categories: [Category(id: 42, name: 'Завтраки')],
            ),
          ),
        ),
        GoRoute(
          path: '/menu',
          builder: (_, state) => Scaffold(
            body: Text('Category: ${state.uri.queryParameters['category']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('На доброе утро'));
    await tester.pumpAndSettle();
    expect(find.text('Category: 42'), findsOneWidget);
  });
}
