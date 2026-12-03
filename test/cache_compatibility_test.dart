import 'package:sloykabakery/core/exceptions.dart';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:sloykabakery/features/menu/domain/product.dart';
import 'package:sloykabakery/features/favorites/data/repositories/favorites_repo.dart';
import 'package:sloykabakery/features/favorites/presentation/view_models/favorites_view_model.dart';

class LegacyProductAdapter extends TypeAdapter<Product> {
  @override
  int get typeId => 1;
  @override
  Product read(BinaryReader reader) => ProductAdapter().read(reader);
  @override
  void write(BinaryWriter writer, Product p) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(p.categoryId)
      ..writeByte(1)
      ..write(p.name)
      ..writeByte(2)
      ..write(p.description)
      ..writeByte(3)
      ..write(p.price)
      ..writeByte(4)
      ..write(p.imageUrl);
  }
}

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('sloyka-cache-test');
    Hive.init(directory.path);
  });
  tearDown(() async {
    await Hive.close();
    Hive.resetAdapters();
    await directory.delete(recursive: true);
  });
  test(
    'invalid favorites are reported without deleting the stored value',
    () async {
      final box = await Hive.openBox<dynamic>('favorites');
      await box.put('products', ['id:1', 17]);
      expect(
        () => FavoritesRepo(box).read(),
        throwsA(isA<DataValidationException>()),
      );
      expect(box.get('products'), ['id:1', 17]);
    },
  );

  test(
    'Existing five-field product cache opens with the new adapter',
    () async {
      Hive.registerAdapter(LegacyProductAdapter());
      final box = await Hive.openBox<Product>('products');
      await box.put(
        'old',
        Product(
          categoryId: 1,
          name: 'Сырники',
          description: '',
          price: 193,
          imageUrl: null,
        ),
      );
      await box.close();
      Hive.resetAdapters();
      Hive.registerAdapter(ProductAdapter());
      final reopened = await Hive.openBox<Product>('products');
      expect(reopened.get('old')!.id, isNull);
      expect(reopened.get('old')!.name, 'Сырники');
    },
  );
  test(
    'Rapid favorite taps persist in order and survive reopening Hive',
    () async {
      var box = await Hive.openBox<List<String>>('favorites');
      final model = FavoritesViewModel(FavoritesRepo(box));
      final product = Product(
        id: 5,
        categoryId: 1,
        name: 'Круассан',
        description: '',
        price: 299,
        imageUrl: null,
      );
      await Future.wait([
        model.toggle(product),
        model.toggle(product),
        model.toggle(product),
      ]);
      model.dispose();
      await box.close();
      box = await Hive.openBox<List<String>>('favorites');
      expect(FavoritesRepo(box).read(), {'id:5'});
    },
  );
}
