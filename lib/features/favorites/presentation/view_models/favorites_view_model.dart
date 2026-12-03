import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../menu/domain/product.dart';
import '../../data/repositories/favorites_repo.dart';

class FavoritesViewModel extends StateNotifier<Set<String>> {
  final FavoritesRepo repository;
  late Set<String> _saved;
  final List<_FavoriteChange> _pending = [];

  FavoritesViewModel(this.repository) : super(repository.read()) {
    _saved = {...state};
  }

  Future<void> toggle(Product product) {
    final selected =
        state.contains(product.favoriteKey) ||
        state.contains(product.legacyFavoriteKey);
    final change = _FavoriteChange(product, !selected);
    _pending.add(change);
    _updateState();
    if (_pending.length == 1) unawaited(_saveChanges());
    return change.completion.future;
  }

  void _updateState() {
    if (!mounted) return;
    final updated = {..._saved};
    for (final change in _pending) {
      change.apply(updated);
    }
    state = updated;
  }

  Future<void> _saveChanges() async {
    while (_pending.isNotEmpty) {
      final change = _pending.first;
      final updated = {..._saved};
      change.apply(updated);
      Object? failure;
      StackTrace? trace;
      try {
        await repository.save(updated);
        _saved = updated;
      } catch (error, stack) {
        failure = error;
        trace = stack;
      }
      _pending.removeAt(0);
      // Rebase pending intentions on the last successful write, not failed UI state.
      _updateState();
      if (failure == null) {
        change.completion.complete();
      } else {
        change.completion.completeError(failure, trace);
      }
    }
  }
}

class _FavoriteChange {
  final Product product;
  final bool selected;
  final completion = Completer<void>();
  _FavoriteChange(this.product, this.selected);

  void apply(Set<String> keys) {
    keys.remove(product.legacyFavoriteKey);
    keys.remove(product.favoriteKey);
    if (selected) keys.add(product.favoriteKey);
  }
}
