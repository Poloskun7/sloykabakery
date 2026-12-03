import 'package:hive/hive.dart';

import '../../../../core/exceptions.dart';

class FavoritesRepo {
  final Box<dynamic> box;
  FavoritesRepo(this.box);

  Set<String> read() {
    final raw = box.get('products');
    if (raw == null) return {};
    // Never silently overwrite an unreadable favorites collection with an empty one.
    if (raw is! List || raw.any((value) => value is! String)) {
      throw const DataValidationException('Invalid favorites storage');
    }
    return Set<String>.from(raw);
  }

  Future<void> save(Set<String> keys) => box.put('products', keys.toList());
}
