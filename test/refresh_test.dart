import 'package:flutter/material.dart';
import 'package:sloykabakery/core/widgets/refreshable_list.dart';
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
  testWidgets(
    'A short list supports pulling, shows an indicator and reports errors',
    (tester) async {
      final response = Completer<void>();
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefreshableList(
              onRefresh: () {
                calls++;
                return response.future;
              },
              children: const [SizedBox(height: 100, child: Text('Данные'))],
            ),
          ),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 1);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(find.text('Данные'), findsOneWidget);
      response.completeError(const NoInternetException());
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Данные'), findsOneWidget);
    },
  );
}
