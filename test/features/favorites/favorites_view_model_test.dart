import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sloykabakery/features/favorites/presentation/view_models/favorites_view_model.dart';
import 'package:sloykabakery/features/menu/domain/product.dart';

import '../../../testing/vitrine_test_support.dart';

class ControlledFavorites extends MemoryFavoritesRepo {
  final writes = <Completer<void>>[];
  @override
  Future<void> save(Set<String> keys) async {
    final write = Completer<void>();
    writes.add(write);
    await write.future;
    saved = {...keys};
  }
}

Product product(int id) => Product(
  id: id,
  categoryId: 1,
  name: 'Dish $id',
  description: '',
  price: 100,
  imageUrl: null,
);

void main() {
  for (final firstFails in [true, false]) {
    for (final secondFails in [true, false]) {
      test(
        'queued writes recover: first=$firstFails second=$secondFails',
        () async {
          final repo = ControlledFavorites();
          final model = FavoritesViewModel(repo);
          addTearDown(model.dispose);
          final first = model.toggle(product(1));
          final firstResult = expectLater(
            first,
            firstFails ? throwsStateError : completes,
          );
          final second = model.toggle(product(2));
          final secondResult = expectLater(
            second,
            secondFails ? throwsStateError : completes,
          );
          expect(model.state, {'id:1', 'id:2'});
          expect(repo.writes, hasLength(1));
          if (firstFails) {
            repo.writes[0].completeError(StateError('disk full'));
          } else {
            repo.writes[0].complete();
          }
          await firstResult;
          expect(repo.writes, hasLength(2));
          if (secondFails) {
            repo.writes[1].completeError(StateError('disk full'));
          } else {
            repo.writes[1].complete();
          }
          await secondResult;
          final expected = {if (!firstFails) 'id:1', if (!secondFails) 'id:2'};
          expect(model.state, expected);
          expect(repo.saved, expected);
        },
      );
    }
  }
  test(
    'a pending removal stays a removal when the preceding addition fails',
    () async {
      final repo = ControlledFavorites();
      final model = FavoritesViewModel(repo);
      addTearDown(model.dispose);
      final first = expectLater(model.toggle(product(1)), throwsStateError);
      final second = model.toggle(product(1));
      repo.writes[0].completeError(StateError('disk full'));
      await first;
      repo.writes[1].complete();
      await second;
      expect(model.state, isEmpty);
      expect(repo.saved, isEmpty);
    },
  );
  test('disposal does not interrupt already requested persistence', () async {
    final repo = ControlledFavorites();
    final model = FavoritesViewModel(repo);
    final result = model.toggle(product(1));
    model.dispose();
    repo.writes.single.complete();
    await result;
    expect(repo.saved, {'id:1'});
  });
}
