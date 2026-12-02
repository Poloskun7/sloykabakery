import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/core/exceptions.dart';
import 'package:sloykabakery/features/menu/data/repositories/menu_data_repo.dart';
import 'package:sloykabakery/features/menu/data/sources/local_menu_data_source.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';

import '../../../../../testing/fakes/mock_api_service.dart';
import '../../../../../testing/fakes/mock_menu_data_box.dart';
import '../../../../../testing/models/test_api_menu_data.dart';
import '../../../../../testing/models/test_menu_data.dart';

void main() {
  late MockApiService mockApiService;
  late MockMenuDataBox mockMenuDataBox;
  late LocalMenuDataSource localDataSource;
  late MenuDataRepo repository;

  setUpAll(() {
    registerFallbackValue(createTestMenuData());
  });

  setUp(() {
    mockApiService = MockApiService();
    mockMenuDataBox = MockMenuDataBox();
    localDataSource = LocalMenuDataSource(mockMenuDataBox);
    repository = MenuDataRepo(mockApiService, localDataSource);
  });

  group('MenuDataRepo successful cases', () {
    test('converts ApiMenuData to MenuData correctly', () async {
      when(
        () => mockApiService.fetchMenuData(),
      ).thenAnswer((_) async => createTestApiMenuData());
      when(
        () => mockMenuDataBox.put('menu', any<MenuData>()),
      ).thenAnswer((_) async {});

      final result = await repository.getMenuData();

      expect(result.categories.first.name, "Десерты");
      expect(result.products.first.name, "Тирамису");
      verify(() => mockMenuDataBox.put('menu', any<MenuData>())).called(1);
    });
  });

  test(
    'cache write failure still returns the successful API response',
    () async {
      when(
        () => mockApiService.fetchMenuData(),
      ).thenAnswer((_) async => createTestApiMenuData());
      when(
        () => mockMenuDataBox.put('menu', any<MenuData>()),
      ).thenThrow(StateError('disk full'));
      final result = await repository.getMenuData(allowCache: false);
      expect(result.products.first.name, 'Тирамису');
    },
  );

  group('MenuDataRepo exception handling', () {
    test(
      'when no internet and cache exists, should return cached data',
      () async {
        mockApiService.mockMenuDataNoInternetError();
        when(
          () => mockMenuDataBox.get('menu'),
        ).thenReturn(createTestMenuData());

        final result = await repository.getMenuData();

        expect(result.products.first.name, 'Тирамису');
        verify(() => mockMenuDataBox.get('menu')).called(1);
      },
    );

    test(
      'when no internet and cache is empty, should throw NoInternetException',
      () async {
        mockApiService.mockMenuDataNoInternetError();
        when(() => mockMenuDataBox.get('menu')).thenReturn(null);

        expect(
          () => repository.getMenuData(),
          throwsA(isA<NoInternetException>()),
        );
      },
    );

    test('throws ApiTimeoutException', () async {
      mockApiService.mockMenuDataApiTimeoutError();

      expect(
        () => repository.getMenuData(),
        throwsA(isA<ApiTimeoutException>()),
      );
    });

    test(
      'timeout falls back to persisted data, but manual refresh reports failure',
      () async {
        mockApiService.mockMenuDataApiTimeoutError();
        final cached = createTestMenuData();
        when(() => mockMenuDataBox.get('menu')).thenReturn(cached);
        expect(await repository.getMenuData(), same(cached));
        await expectLater(
          repository.getMenuData(allowCache: false),
          throwsA(isA<ApiTimeoutException>()),
        );
        verify(() => mockMenuDataBox.get('menu')).called(1);
      },
    );

    test('throws ApiException on server error', () async {
      mockApiService.mockMenuDataServerError();

      expect(() => repository.getMenuData(), throwsA(isA<ApiException>()));
    });
  });
}
