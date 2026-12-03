import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../../core/themes/theme.dart';
import '../../../menu/domain/product.dart';
import '../../../menu/presentation/widgets/product_details_dialog.dart';
import '../../../menu/presentation/widgets/product_image.dart';
import 'brand_spark.dart';

class HomeHero extends StatelessWidget {
  final Product? featured;
  const HomeHero({super.key, this.featured});
  void _openProduct(BuildContext context) {
    final product = featured;
    if (product == null) {
      context.go('/menu');
    } else {
      showProductDetails(context, product);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: AppColors.richPurplishRedColor,
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(AppDimens.radiusHero),
      ),
    ),
    padding: const EdgeInsets.fromLTRB(0, AppDimens.spaceXl, 0, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.pagePadding,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ВКУСНО ЖИТЬ В СВОЁМ РИТМЕ',
                      style: AppTextStyles.eyebrow.copyWith(
                        color: AppColors.onBrand,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spaceLg),
                    Text(
                      'Слой за\nслоем.',
                      style: AppTextStyles.hero.copyWith(
                        color: AppColors.onBrand,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spaceMd),
                    Text(
                      'Каждый день.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.onBrand,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: AppDimens.space2xl),
                  ],
                ),
                const Positioned(right: 8, top: 103, child: BrandSpark()),
              ],
            ),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radiusHero),
          child: SizedBox(
            height: AppDimens.heroImageHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: () => _openProduct(context),
                  child: ProductImage(
                    imageUrl: featured?.imageUrl,
                    name: featured?.name ?? 'Свежая выпечка',
                  ),
                ),
                Positioned(
                  bottom: AppDimens.spaceLg,
                  left: AppDimens.spaceLg,
                  right: AppDimens.spaceLg,
                  child: Material(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppDimens.radiusTile),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppDimens.radiusTile),
                      onTap: () => _openProduct(context),
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimens.spaceLg),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    featured?.name ?? 'Что-нибудь вкусное',
                                    style: AppTextStyles.label,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: AppDimens.spaceXs),
                                  if (featured != null)
                                    Text(
                                      '${featured!.price} ₽',
                                      style: AppTextStyles.heading.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              color: AppColors.ink,
                              size: AppDimens.iconSm,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
