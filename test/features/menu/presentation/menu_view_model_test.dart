import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';
import 'package:sloykabakery/features/menu/presentation/view_models/menu_view_model.dart';

import '../../../../testing/fakes/mock_menu_data_repo.dart';
import '../../../../testing/models/test_menu_data.dart';

void main() {
  test('refresh falls back when the selected category disappears', () async {
    final repo = MockMenuDataRepo();
    final initial = createTestMenuData();
    when(() => repo.getMenuData()).thenAnswer((_) async => initial);
    final model = MenuViewModel(repository: repo);
    addTearDown(model.dispose);
    await model.loadMenuData();
    model.selectCategory(initial.categories.last.id);

    when(() => repo.getMenuData(allowCache: false)).thenAnswer(
      (_) async =>
          MenuData(categories: [initial.categories.first], products: []),
    );
    await model.refresh();
    expect(model.state.selectedCategoryId, initial.categories.first.id);

    when(
      () => repo.getMenuData(allowCache: false),
    ).thenAnswer((_) async => MenuData(categories: [], products: []));
    await model.refresh();
    expect(model.getCategories(), isEmpty);
    expect(model.getProductsByCategory(), isEmpty);
  });
}
