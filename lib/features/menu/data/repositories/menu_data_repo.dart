import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:sloykabakery/core/exceptions.dart';
import 'package:sloykabakery/core/network/api_service.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';

import '../sources/local_menu_data_source.dart';

class MenuDataRepo {
  final ApiService apiService;
  final LocalMenuDataSource localDataSource;

  MenuDataRepo(this.apiService, this.localDataSource);

  Future<MenuData> getMenuData({bool allowCache = true}) async {
    try {
      final apiMenuData = await apiService.fetchMenuData();

      final menuData = apiMenuData.toDomain();
      // A cache failure must not discard a valid server response.
      try {
        await localDataSource.saveMenuData(menuData);
      } catch (_) {
        dev.log('Could not persist API cache');
      }
      _prefetchImages(menuData);

      return menuData;
    } on NetworkException {
      if (!allowCache) rethrow;
      // Reuse the last successful response for connection failures and timeouts.
      try {
        final cached = await localDataSource.getMenuData();
        if (cached != null) return cached;
      } catch (_) {
        dev.log('Could not read API cache');
      }
      rethrow;
    } on AppException {
      rethrow;
    } catch (e, s) {
      dev.log('Unexpected repository error', error: e, stackTrace: s);
      throw const AppException('Failed to load menu data');
    }
  }

  void _prefetchImages(MenuData menuData) {
    for (final product in menuData.products) {
      final url = product.imageUrl?.trim();
      if (url == null || url.isEmpty) continue;
      unawaited(_downloadImage(url));
    }
  }

  Future<void> _downloadImage(String url) async {
    try {
      await DefaultCacheManager().getSingleFile(url);
    } catch (_) {}
  }
}
