import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/core/exceptions.dart';
import 'package:sloykabakery/features/menu/presentation/view_models/menu_view_model.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';
import '../testing/fakes/mock_menu_data_repo.dart';
import '../testing/models/test_menu_data.dart';

void main() {
  test(
    'Menu refresh shares requests, keeps data and selected category on failure',
    () async {
      final repo = MockMenuDataRepo();
      final data = createTestMenuData();
      when(() => repo.getMenuData()).thenAnswer((_) async => data);
      final model = MenuViewModel(repository: repo);
      addTearDown(model.dispose);
      await model.loadMenuData();
      model.selectCategory(data.categories.last.id);
      final response = Completer<MenuData>();
      when(
        () => repo.getMenuData(allowCache: false),
      ).thenAnswer((_) => response.future);
      final first = model.refresh();
      final second = model.refresh();
      expect(identical(first, second), isTrue);
      expect(model.state.menuData, same(data));
      final expectation = expectLater(
        first,
        throwsA(isA<ApiTimeoutException>()),
      );
      response.completeError(const ApiTimeoutException());
      await expectation;
      expect(model.state.menuData, same(data));
      expect(model.state.selectedCategoryId, data.categories.last.id);
      when(
        () => repo.getMenuData(allowCache: false),
      ).thenAnswer((_) async => data);
      await model.refresh();
      verify(() => repo.getMenuData(allowCache: false)).called(2);
    },
  );
}
