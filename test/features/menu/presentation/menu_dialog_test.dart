import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sloykabakery/core/themes/theme.dart';
import 'package:sloykabakery/features/menu/domain/product.dart';
import 'package:sloykabakery/features/menu/presentation/widgets/menu_dialog.dart';
import 'package:sloykabakery/features/menu/presentation/widgets/category_products_dialog.dart';

void main() {
  testWidgets(
    'A long category dialog stays centered and scrolls at large text scale',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final products = List.generate(
        30,
        (i) => Product(
          categoryId: 1,
          name: 'Длинное название блюда $i',
          description: '',
          price: 100,
          imageUrl: null,
        ),
      );
      Product? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                child: const Text('Открыть'),
                onPressed: () async {
                  selected = await showMenuDialog<Product>(
                    context,
                    CategoryProductsDialog(
                      category: 'Завтраки',
                      products: products,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      final content = find.byType(SingleChildScrollView);
      final rect = tester.getRect(content);
      expect(rect.height, lessThanOrEqualTo(640 * .9));
      expect(rect.center.dy, closeTo(320, 1));
      await tester.scrollUntilVisible(
        find.text('Длинное название блюда 29'),
        400,
        scrollable: find.descendant(
          of: content,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Длинное название блюда 29'));
      await tester.pumpAndSettle();
      expect(selected, products.last);
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
