import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../../core/themes/theme.dart';
import '../../../menu/domain/category.dart';

class HomeCategoryTiles extends StatelessWidget {
  final List<Category> categories;
  const HomeCategoryTiles({super.key, required this.categories});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      spacing: AppDimens.spaceMd,
      runSpacing: AppDimens.spaceMd,
      children: [
        for (final item in const [
          ('На доброе утро', Icons.wb_sunny_outlined, 'завтрак'),
          ('Из печи', Icons.bakery_dining_outlined, 'выпеч'),
          ('Кофе-пауза', Icons.coffee_outlined, 'кофе'),
          ('Сладкий момент', Icons.favorite_border, 'десерт'),
        ])
          SizedBox(
            width: (constraints.maxWidth - AppDimens.spaceMd) / 2,
            child: Material(
              color: item.$3 == 'выпеч' || item.$3 == 'кофе'
                  ? AppColors.tile
                  : AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusTile),
                side: const BorderSide(color: AppColors.tile),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppDimens.radiusTile),
                onTap: () {
                  final category = categories
                      .where((c) => c.name.toLowerCase().contains(item.$3))
                      .firstOrNull;
                  context.go(
                    category == null
                        ? '/menu'
                        : '/menu?category=${category.id}',
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.spaceXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        item.$2,
                        color: AppColors.richPurplishRedColor,
                        size: AppDimens.iconMd,
                      ),
                      const SizedBox(height: AppDimens.space2xl),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.$1,
                              style: AppTextStyles.secondary.copyWith(
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
