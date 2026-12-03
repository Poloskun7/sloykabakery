import 'package:hive/hive.dart';

import '../../domain/cafe.dart';

class LocalCafeSource {
  // Hive decodes lists dynamically, including caches from previous app versions.
  final Box<dynamic> _box;
  LocalCafeSource(this._box);

  Future<void> saveCafes(List<Cafe> cafes) => _box.put('cafe', cafes);

  Future<List<Cafe>?> getCafes() async {
    final raw = _box.get('cafe');
    if (raw is! List || raw.any((value) => value is! Cafe)) return null;
    return List<Cafe>.from(raw);
  }
}
