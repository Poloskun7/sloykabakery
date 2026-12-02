import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:sloykabakery/features/cafes/data/repositories/cafe_repo.dart';
import 'package:sloykabakery/core/network/api_service_provider.dart';

import '../../data/sources/local_cafe_source.dart';

final cafesRepoProvider = Provider<CafeRepo>((ref) {
  final apiService = ref.read(apiServiceProvider);
  final cacheBox = Hive.box('CafesBox');
  final localDataSource = LocalCafeSource(cacheBox);
  return CafeRepo(apiService, localDataSource);
});
