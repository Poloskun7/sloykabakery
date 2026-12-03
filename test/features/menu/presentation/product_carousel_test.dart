import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sloykabakery/features/menu/domain/product.dart';
import 'package:sloykabakery/features/menu/presentation/widgets/product_carousel.dart';

import '../../../../testing/vitrine_test_support.dart';

void main() {
  final products = List.generate(
    3,
    (i) => Product(
      id: i,
      categoryId: 1,
      name: 'Блюдо $i',
      description: '',
      price: 100,
      imageUrl: null,
    ),
  );
  for (final scale in [1.0, 1.5]) {
    testWidgets('Swipe and arrows share the page at text scale $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: SingleChildScrollView(
              child: SizedBox(
                width: 276,
                child: ProductCarousel(
                  products: products,
                  categoryName: 'Завтраки',
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('01 / 03'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-260, 0));
      await tester.pumpAndSettle();
      expect(find.text('02 / 03'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Предыдущее блюдо'));
      await tester.tap(find.byTooltip('Предыдущее блюдо'));
      await tester.pumpAndSettle();
      expect(find.text('01 / 03'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Предыдущее блюдо',
              ),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
