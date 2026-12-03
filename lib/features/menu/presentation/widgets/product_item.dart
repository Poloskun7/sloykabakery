import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../../core/themes/theme.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../domain/product.dart';
import 'product_image.dart';
import 'product_details_dialog.dart';

class ProductItem extends StatelessWidget {
  final Product product;
  const ProductItem({super.key, required this.product});
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.background,
    child: InkWell(
      onTap: () => showProductDetails(context, product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusTile),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ProductImage(
                    imageUrl: product.imageUrl,
                    name: product.name,
                  ),
                ),
                Positioned(
                  top: AppDimens.spaceXs,
                  right: AppDimens.spaceXs,
                  child: FavoriteButton(product: product),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppDimens.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppDimens.spaceXs),
                Text(
                  product.description.isEmpty
                      ? 'Подробнее о блюде'
                      : product.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.secondary.copyWith(fontSize: 10),
                ),
                const SizedBox(height: AppDimens.spaceSm),
                Text(
                  '${product.price} ₽',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.richPurplishRedColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
