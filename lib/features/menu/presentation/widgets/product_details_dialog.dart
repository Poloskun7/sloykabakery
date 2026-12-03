import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/dimens.dart';
import '../../../../core/themes/theme.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../domain/product.dart';
import '../providers/menu_view_model_provider.dart';
import 'menu_dialog.dart';
import 'product_image.dart';

void showProductDetails(BuildContext context, Product product) {
  final router = GoRouter.of(context);
  showMenuDialog<void>(
    context,
    ProductDetailsDialog(
      product: product,
      onFindCafe: () {
        Navigator.of(context, rootNavigator: true).pop();
        router.go('/cafes');
      },
    ),
  );
}

class ProductDetailsDialog extends ConsumerWidget {
  final Product product;
  final VoidCallback onFindCafe;
  const ProductDetailsDialog({
    super.key,
    required this.product,
    required this.onFindCafe,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(menuViewModelProvider).menuData?.categories;
    final category = categories
        ?.where((c) => c.id == product.categoryId)
        .firstOrNull;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: AppDimens.detailImageHeight,
          width: double.infinity,
          child: ProductImage(imageUrl: product.imageUrl, name: product.name),
        ),
        Padding(
          padding: AppDimens.dialogContentPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (category != null)
                Text(category.name.toUpperCase(), style: AppTextStyles.eyebrow),
              const SizedBox(height: AppDimens.spaceMd),
              Text(product.name, style: AppTextStyles.detailTitle),
              const SizedBox(height: AppDimens.spaceLg),
              Text('${product.price} ₽', style: AppTextStyles.detailPrice),
              const SizedBox(height: AppDimens.spaceLg),
              Text(
                product.description.isEmpty
                    ? 'Подробности о составе можно уточнить в кофейне.'
                    : product.description,
                style: AppTextStyles.detailDescription,
              ),
              const SizedBox(height: AppDimens.space2xl),
              SizedBox(
                width: double.infinity,
                child: FavoriteButton(product: product, expanded: true),
              ),
              const SizedBox(height: AppDimens.spaceSm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onFindCafe,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Найти кофейню',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: AppDimens.spaceSm),
                      Icon(Icons.location_on_outlined, size: AppDimens.iconSm),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
