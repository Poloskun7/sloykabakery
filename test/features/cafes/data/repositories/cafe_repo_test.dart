import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/core/exceptions.dart';
import 'package:sloykabakery/features/cafes/data/repositories/cafe_repo.dart';
import 'package:sloykabakery/features/cafes/data/sources/local_cafe_source.dart';
import 'package:sloykabakery/features/cafes/domain/cafe.dart';

import '../../../../../testing/fakes/mock_api_service.dart';
import '../../../../../testing/fakes/mock_cafe_box.dart';
import '../../../../../testing/models/test_api_cafe.dart';
import '../../../../../testing/models/test_cafe.dart';

void main() {
  late MockApiService mockApiService;
  late MockCafeBox mockCafeBox;
  late LocalCafeSource localCafesSource;
  late CafeRepo repository;

  setUpAll(() {
    registerFallbackValue(createTestCafes());
  });

  setUp(() {
    mockApiService = MockApiService();
    mockCafeBox = MockCafeBox();
    localCafesSource = LocalCafeSource(mockCafeBox);
    repository = CafeRepo(mockApiService, localCafesSource);
  });

  group('CafeRepo successful cases', () {
    test('converts ApiCafe to Cafe correctly', () async {
      when(
        () => mockApiService.fetchCafes(),
      ).thenAnswer((_) async => createTestApiCafes());
      when(
        () => mockCafeBox.put('cafe', any<List<Cafe>>()),
      ).thenAnswer((_) async {});

      final result = await repository.getCafes();

      expect(result.length, 2);
      expect(result.first.id, 1);
      expect(result.first.address, 'Mockoy');

      verify(() => mockCafeBox.put('cafe', any<List<Cafe>>())).called(1);
    });
  });

  test(
    'cache write failure still returns the successful API response',
    () async {
      when(
        () => mockApiService.fetchCafes(),
      ).thenAnswer((_) async => createTestApiCafes());
      when(
        () => mockCafeBox.put('cafe', any<List<Cafe>>()),
      ).thenThrow(StateError('disk full'));
      final result = await repository.getCafes(allowCache: false);
      expect(result.first.address, 'Mockoy');
    },
  );

  test(
    'malformed cached list does not escape as a delayed cast error',
    () async {
      mockApiService.mockCafesNoInternetError();
      when(() => mockCafeBox.get('cafe')).thenReturn(['invalid']);
      await expectLater(
        repository.getCafes(),
        throwsA(isA<NetworkException>()),
      );
    },
  );

  group('CafeRepo exception handling', () {
    test(
      'when no internet and cache exists, should return cached data',
      () async {
        mockApiService.mockCafesNoInternetError();
        when(() => mockCafeBox.get('cafe')).thenReturn(createTestCafes());

        final result = await repository.getCafes();

        expect(result.length, 2);
        expect(result.first.id, 1);
        expect(result.first.address, 'Mockoy');

        verify(() => mockCafeBox.get('cafe')).called(1);
      },
    );

    test(
      'when no internet and cache is empty, should throw NoInternetException',
      () async {
        mockApiService.mockCafesNoInternetError();
        when(() => mockCafeBox.get('cafe')).thenReturn(null);

        expect(
          () => repository.getCafes(),
          throwsA(isA<NoInternetException>()),
        );
      },
    );

    test('throws ApiTimeoutException', () async {
      mockApiService.mockCafesApiTimeoutError();

      expect(() => repository.getCafes(), throwsA(isA<ApiTimeoutException>()));
    });

    test(
      'timeout falls back to persisted data, but manual refresh reports failure',
      () async {
        mockApiService.mockCafesApiTimeoutError();
        final cached = createTestCafes();
        when(() => mockCafeBox.get('cafe')).thenReturn(cached);
        final result = await repository.getCafes();
        expect(result.map((cafe) => cafe.id), cached.map((cafe) => cafe.id));
        await expectLater(
          repository.getCafes(allowCache: false),
          throwsA(isA<ApiTimeoutException>()),
        );
        verify(() => mockCafeBox.get('cafe')).called(1);
      },
    );

    test('throws ApiException on server error', () async {
      mockApiService.mockCafesServerError();

      expect(() => repository.getCafes(), throwsA(isA<ApiException>()));
    });
  });
}
