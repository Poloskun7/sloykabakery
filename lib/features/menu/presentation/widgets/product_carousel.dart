import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../../core/themes/theme.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../domain/product.dart';
import 'product_details_dialog.dart';
import 'product_image.dart';

class ProductCarousel extends StatefulWidget {
  final List<Product> products;
  final String categoryName;
  const ProductCarousel({
    super.key,
    required this.products,
    required this.categoryName,
  });
  @override
  State<ProductCarousel> createState() => _ProductCarouselState();
}

class _ProductCarouselState extends State<ProductCarousel> {
  final _controller = PageController();
  int _index = 0;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(int delta) {
    final next = (_index + delta).clamp(0, widget.products.length - 1);
    _controller.animateToPage(
      next,
      duration: AppDimens.animationDuration,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              // Measure the longest title so every page fits, including larger system text.
              final scaler = MediaQuery.textScalerOf(context);
              double titleHeight = 0;
              for (final product in widget.products) {
                final painter =
                    TextPainter(
                      text: TextSpan(
                        text: product.name,
                        style: AppTextStyles.productTitle,
                      ),
                      textDirection: Directionality.of(context),
                      textScaler: scaler,
                    )..layout(
                      maxWidth:
                          constraints.maxWidth - AppDimens.pagePadding * 2,
                    );
                if (painter.height > titleHeight) titleHeight = painter.height;
                painter.dispose();
              }
              final height =
                  AppDimens.productImageHeight +
                  titleHeight +
                  AppDimens.spaceXl +
                  scaler.scale(12) +
                  AppDimens.spaceSm +
                  AppDimens.spaceLg +
                  AppDimens.tapTarget;
              return SizedBox(
                height: height,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: widget.products.length,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (context, index) {
                      final product = widget.products[index];
                      return Material(
                        color: AppColors.surface,
                        child: InkWell(
                          onTap: () => showProductDetails(context, product),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  SizedBox(
                                    height: AppDimens.productImageHeight,
                                    width: double.infinity,
                                    child: ProductImage(
                                      imageUrl: product.imageUrl,
                                      name: product.name,
                                    ),
                                  ),
                                  Positioned(
                                    top: AppDimens.spaceMd,
                                    right: AppDimens.spaceMd,
                                    child: FavoriteButton(product: product),
                                  ),
                                  Positioned(
                                    bottom: AppDimens.spaceMd,
                                    left: AppDimens.spaceLg,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(
                                          AppDimens.radiusPill,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppDimens.spaceMd,
                                          vertical: AppDimens.spaceXs,
                                        ),
                                        child: Text(
                                          '${(index + 1).toString().padLeft(2, '0')} / ${widget.products.length.toString().padLeft(2, '0')}',
                                          style: AppTextStyles.label,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppDimens.pagePadding,
                                    AppDimens.spaceXl,
                                    AppDimens.pagePadding,
                                    0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.categoryName.toUpperCase(),
                                        style: AppTextStyles.productCategory,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: AppDimens.spaceSm),
                                      Text(
                                        product.name,
                                        style: AppTextStyles.productTitle,
                                      ),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${product.price} ₽',
                                              style: AppTextStyles.price,
                                            ),
                                          ),
                                          IconButton.filled(
                                            style: IconButton.styleFrom(
                                              fixedSize: const Size.square(
                                                AppDimens.tapTarget,
                                              ),
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            tooltip: 'Подробнее о блюде',
                                            onPressed: () => showProductDetails(
                                              context,
                                              product,
                                            ),
                                            icon: const Icon(
                                              Icons.arrow_forward,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.pagePadding,
              AppDimens.spaceLg,
              AppDimens.pagePadding,
              AppDimens.spaceMd,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _PagerButton(
                  tooltip: 'Предыдущее блюдо',
                  icon: Icons.arrow_back,
                  onPressed: _index > 0 ? () => _move(-1) : null,
                ),
                const Expanded(
                  child: Text(
                    'Листайте и выбирайте',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.pagerCaption,
                  ),
                ),
                _PagerButton(
                  tooltip: 'Следующее блюдо',
                  icon: Icons.arrow_forward,
                  onPressed: _index < widget.products.length - 1
                      ? () => _move(1)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PagerButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  const _PagerButton({
    required this.tooltip,
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? .3 : 1,
    child: IconButton.outlined(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppDimens.tapTarget),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: AppColors.ink,
        disabledForegroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.border),
        shape: const CircleBorder(),
      ),
      icon: Icon(icon, size: AppDimens.iconMd),
    ),
  );
}
