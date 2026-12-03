import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/core/themes/theme.dart';
import 'package:sloykabakery/features/favorites/data/repositories/favorites_repo.dart';
import 'package:sloykabakery/features/favorites/presentation/providers/favorites_provider.dart';

class MemoryFavoritesRepo extends Mock implements FavoritesRepo {
  Set<String> saved = {};
  @override
  Set<String> read() => {...saved};
  @override
  Future<void> save(Set<String> keys) async {
    saved = {...keys};
  }
}

Widget testApp(Widget child, {MemoryFavoritesRepo? favorites}) => ProviderScope(
  overrides: [
    favoritesRepoProvider.overrideWithValue(favorites ?? MemoryFavoritesRepo()),
  ],
  child: MaterialApp(
    theme: appTheme(),
    home: Scaffold(body: child),
  ),
);
