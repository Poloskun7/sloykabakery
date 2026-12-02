import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/core/exceptions.dart';
import 'package:sloykabakery/core/widgets/refreshable_list.dart';
import 'package:sloykabakery/features/menu/presentation/view_models/menu_view_model.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';
import 'package:sloykabakery/features/cafes/data/repositories/cafe_repo.dart';
import 'package:sloykabakery/features/cafes/domain/cafe.dart';
import 'package:sloykabakery/features/cafes/presentation/providers/cafes_repo_provider.dart';
import 'package:sloykabakery/features/cafes/presentation/providers/cafes_provider.dart';
import '../testing/fakes/mock_menu_data_repo.dart';
import '../testing/models/test_menu_data.dart';
import '../testing/models/test_cafe.dart';

class MockCafeRepo extends Mock implements CafeRepo {}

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

  test(
    'Cafe refresh keeps previous data on error and can retry successfully',
    () async {
      final repo = MockCafeRepo();
      final data = createTestCafes();
      when(() => repo.getCafes()).thenAnswer((_) async => data);
      final container = ProviderContainer(
        overrides: [cafesRepoProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      await container.read(cafesProvider.future);
      final notifier = container.read(cafesProvider.notifier);
      final response = Completer<List<Cafe>>();
      when(
        () => repo.getCafes(allowCache: false),
      ).thenAnswer((_) => response.future);
      final first = notifier.refresh();
      expect(identical(first, notifier.refresh()), isTrue);
      expect(container.read(cafesProvider).value, same(data));
      final expectation = expectLater(
        first,
        throwsA(isA<NoInternetException>()),
      );
      response.completeError(const NoInternetException());
      await expectation;
      expect(container.read(cafesProvider).value, same(data));
      when(() => repo.getCafes(allowCache: false)).thenAnswer((_) async => []);
      await notifier.refresh();
      expect(container.read(cafesProvider).value, isEmpty);
      verify(() => repo.getCafes(allowCache: false)).called(2);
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
