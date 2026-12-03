import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sloykabakery/features/menu/presentation/widgets/product_image.dart';

void main() {
  for (final url in [null, '', '   ']) {
    testWidgets('Missing image URL ($url) uses the bundled fallback', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProductImage(imageUrl: url, name: 'Сырники'),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        'assets/image_not_supported_outlined.png',
      );
    });
  }
}
