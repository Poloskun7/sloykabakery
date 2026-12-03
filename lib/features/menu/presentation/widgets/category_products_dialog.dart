import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../../core/themes/theme.dart';
import '../../domain/product.dart';
import 'menu_dialog.dart';
import 'product_details_dialog.dart';

Future<void> showCategoryProducts(
  BuildContext context,
  String category,
  List<Product> products,
) async {
  final product = await showMenuDialog<Product>(
    context,
    CategoryProductsDialog(category: category, products: products),
  );
  // Replace the category dialog instead of stacking two modal routes.
  if (product != null && context.mounted) {
    showProductDetails(context, product);
  }
}

class CategoryProductsDialog extends StatelessWidget {
  final String category;
  final List<Product> products;
  const CategoryProductsDialog({
    super.key,
    required this.category,
    required this.products,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppDimens.dialogContentPadding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(right: AppDimens.tapTarget),
          child: Text('ВСЕ БЛЮДА РАЗДЕЛА', style: AppTextStyles.eyebrow),
        ),
        const SizedBox(height: AppDimens.spaceMd),
        Text(category, style: AppTextStyles.detailTitle),
        const SizedBox(height: AppDimens.space2xl),
        for (final product in products)
          InkWell(
            onTap: () => Navigator.pop(context, product),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: AppDimens.spaceLg),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(product.name, style: AppTextStyles.button),
                  ),
                  const SizedBox(width: AppDimens.spaceLg),
                  Text('${product.price} ₽', style: AppTextStyles.listPrice),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
