import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:sloykabakery/features/menu/data/repositories/menu_data_repo.dart';
import 'package:sloykabakery/core/network/api_service_provider.dart';

import '../../data/sources/local_menu_data_source.dart';
import '../../domain/menu_data.dart';

final menuDataRepoProvider = Provider<MenuDataRepo>((ref) {
  final apiService = ref.read(apiServiceProvider);
  final cacheBox = Hive.box<MenuData>('menuDataBox');
  final localDataSource = LocalMenuDataSource(cacheBox);
  return MenuDataRepo(apiService, localDataSource);
});
