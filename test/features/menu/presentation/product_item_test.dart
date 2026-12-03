import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sloykabakery/features/menu/presentation/widgets/product_item.dart';

import '../../../../testing/models/test_product_item.dart';
import '../../../../testing/vitrine_test_support.dart';

void main() {
  testWidgets('Product card displays price and toggles a persisted favorite', (
    tester,
  ) async {
    final repo = MemoryFavoritesRepo();
    final product = TestProducts.testProduct();
    await tester.pumpWidget(
      testApp(
        SingleChildScrollView(
          child: SizedBox(width: 180, child: ProductItem(product: product)),
        ),
        favorites: repo,
      ),
    );
    expect(find.text('Тирамису'), findsOneWidget);
    expect(find.text('100 ₽'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(repo.saved, contains(product.favoriteKey));
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
