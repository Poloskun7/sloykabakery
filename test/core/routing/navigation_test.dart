import 'package:sloykabakery/features/cafes/domain/cafe.dart';
import 'package:sloykabakery/features/cafes/presentation/providers/cafes_provider.dart';
import 'package:sloykabakery/features/cafes/presentation/view_models/cafes_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/features/menu/presentation/providers/menu_data_repo_provider.dart';
import 'package:sloykabakery/features/favorites/presentation/providers/favorites_provider.dart';

import '../../../testing/fakes/mock_menu_data_repo.dart';
import '../../../testing/models/test_menu_data.dart';
import '../../../testing/vitrine_test_support.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:sloykabakery/core/routing/router.dart';
import 'package:sloykabakery/core/themes/theme.dart';
import 'package:sloykabakery/features/home/presentation/home_screen.dart';
import 'package:sloykabakery/features/menu/presentation/menu_screen.dart';
import 'package:sloykabakery/features/cafes/presentation/cafes_screen.dart';
import 'package:sloykabakery/features/favorites/presentation/favorites_screen.dart';

void main() {
  testWidgets('Switches between all four tabs repeatedly', (tester) async {
    final router = createRouter();
    addTearDown(router.dispose);

    final menu = MockMenuDataRepo();
    when(() => menu.getMenuData())
        .thenAnswer((_) async => createTestMenuData());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          menuDataRepoProvider.overrideWithValue(menu),
          cafesProvider.overrideWith(_EmptyCafes.new),
          cafeMapBuilderProvider.overrideWithValue(
            (cafes, selected, resetVersion) => const SizedBox(),
          ),
          favoritesRepoProvider.overrideWithValue(MemoryFavoritesRepo()),
        ],
        child: MaterialApp.router(theme: appTheme(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    for (var round = 0; round < 2; round++) {
      await tester.tap(find.widgetWithText(TextButton, 'Меню'));
      await tester.pumpAndSettle();
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);

      await tester.tap(find.widgetWithText(TextButton, 'Кофейни'));
      await tester.pumpAndSettle();
      expect(find.byType(CafesScreen), findsOneWidget);
      expect(find.byType(MenuScreen), findsNothing);

      await tester.tap(find.byTooltip('Избранное'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesScreen), findsOneWidget);
      expect(find.byType(CafesScreen), findsNothing);

      await tester.tap(find.widgetWithText(TextButton, 'Витрина'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(FavoritesScreen), findsNothing);
    }
  });
}

class _EmptyCafes extends CafesViewModel {
  @override
  Future<List<Cafe>> build() async => [];
}
