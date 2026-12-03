import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../data/repositories/favorites_repo.dart';
import '../view_models/favorites_view_model.dart';

final favoritesRepoProvider = Provider<FavoritesRepo>(
  (ref) => FavoritesRepo(Hive.box('favoritesBox')),
);
final favoritesProvider =
    StateNotifierProvider<FavoritesViewModel, Set<String>>(
      (ref) => FavoritesViewModel(ref.watch(favoritesRepoProvider)),
    );
