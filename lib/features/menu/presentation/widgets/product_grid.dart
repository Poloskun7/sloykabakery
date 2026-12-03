import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/dimens.dart';
import '../../domain/product.dart';
import 'product_item.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  const ProductGrid({super.key, required this.products});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      spacing: AppDimens.spaceMd,
      runSpacing: AppDimens.spaceMd,
      children: products
          .map(
            (p) => SizedBox(
              width: (constraints.maxWidth - AppDimens.spaceMd) / 2,
              child: ProductItem(product: p),
            ),
          )
          .toList(),
    ),
  );
}
