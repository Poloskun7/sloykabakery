import 'package:sloykabakery/core/network/api_service.dart';
import 'package:sloykabakery/features/cafes/domain/cafe.dart';

import '../../../../core/exceptions.dart';
import '../sources/local_cafe_source.dart';

import 'dart:developer' as dev;

class CafeRepo {
  final ApiService apiService;
  final LocalCafeSource localCafeSource;

  CafeRepo(this.apiService, this.localCafeSource);

  Future<List<Cafe>> getCafes({bool allowCache = true}) async {
    try {
      final apiCafes = await apiService.fetchCafes();

      final cafes = apiCafes.map((apiCafe) => apiCafe.toDomain()).toList();
      // A cache failure must not discard a valid server response.
      try {
        await localCafeSource.saveCafes(cafes);
      } catch (_) {
        dev.log('Could not persist API cache');
      }

      return cafes;
    } on NetworkException {
      if (!allowCache) rethrow;
      // Reuse the last successful response for connection failures and timeouts.
      try {
        final cached = await localCafeSource.getCafes();
        if (cached != null) return cached;
      } catch (_) {
        dev.log('Could not read API cache');
      }
      rethrow;
    } on AppException {
      rethrow;
    } catch (e, s) {
      dev.log('Unexpected repository error', error: e, stackTrace: s);
      throw const AppException('Failed to load cafes');
    }
  }
}
