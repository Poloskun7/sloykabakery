import 'package:material_ui/material_ui.dart';

import '../themes/colors.dart';
import '../themes/dimens.dart';
import '../themes/theme.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimens.pagePadding,
      vertical: AppDimens.space5xl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: AppDimens.iconLg,
          color: AppColors.richPurplishRedColor,
        ),
        const SizedBox(height: AppDimens.spaceXl),
        Text(title, style: AppTextStyles.heading, textAlign: TextAlign.center),
        const SizedBox(height: AppDimens.spaceMd),
        Text(
          message,
          style: AppTextStyles.secondary,
          textAlign: TextAlign.center,
        ),
        if (onAction != null) ...[
          const SizedBox(height: AppDimens.space2xl),
          FilledButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ],
    ),
  );
}
