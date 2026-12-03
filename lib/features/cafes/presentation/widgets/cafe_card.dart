import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../../core/themes/theme.dart';
import '../../domain/cafe.dart';

class CafeCard extends StatelessWidget {
  final Cafe cafe;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onOpenMap;
  const CafeCard({
    super.key,
    required this.cafe,
    required this.selected,
    required this.onSelect,
    required this.onOpenMap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusTile),
      side: BorderSide(
        color: selected ? AppColors.richPurplishRedColor : AppColors.surface,
      ),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppDimens.radiusTile),
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.spaceXl),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: AppDimens.spaceLg,
                  backgroundColor: selected
                      ? AppColors.richPurplishRedColor
                      : AppColors.chip,
                  child: Text(
                    cafe.id.toString().padLeft(2, '0'),
                    style: AppTextStyles.label.copyWith(
                      color: selected
                          ? AppColors.onBrand
                          : AppColors.richPurplishRedColor,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimens.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cafe.address,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (cafe.extra.isNotEmpty) ...[
                        const SizedBox(height: AppDimens.spaceXs),
                        Text(cafe.extra, style: AppTextStyles.secondary),
                      ],
                      const SizedBox(height: AppDimens.spaceSm),
                      Text(cafe.workTime, style: AppTextStyles.secondary),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: AppDimens.iconSm),
              ],
            ),
            if (selected)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppDimens.space4xl,
                  top: AppDimens.spaceSm,
                ),
                child: TextButton(
                  onPressed: onOpenMap,
                  child: const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Открыть в Яндекс Картах',
                          style: AppTextStyles.label,
                        ),
                      ),
                      Icon(Icons.arrow_forward, size: AppDimens.iconSm),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
