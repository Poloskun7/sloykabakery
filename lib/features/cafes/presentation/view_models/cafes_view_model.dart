import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/cafe.dart';
import '../providers/cafes_repo_provider.dart';

class CafesViewModel extends AsyncNotifier<List<Cafe>> {
  Future<void>? _pendingRefresh;
  int _generation = 0;

  @override
  Future<List<Cafe>> build() {
    ref.onDispose(() => _generation++);
    return ref.watch(cafesRepoProvider).getCafes();
  }

  Future<void> refresh() {
    if (state.isLoading) return future.then((_) {});
    return _pendingRefresh ??= _refresh().whenComplete(() {
      _pendingRefresh = null;
    });
  }

  Future<void> _refresh() async {
    final generation = _generation;
    try {
      final cafes = await ref
          .read(cafesRepoProvider)
          .getCafes(allowCache: false);
      // Ignore a response from a provider that has since been disposed/rebuilt.
      if (generation == _generation) state = AsyncData(cafes);
    } catch (error, stack) {
      if (generation != _generation) return;
      if (!state.hasValue) state = AsyncError(error, stack);
      rethrow;
    }
  }
}
