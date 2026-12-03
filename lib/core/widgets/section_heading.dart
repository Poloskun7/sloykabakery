import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';
import '../themes/theme.dart';

class SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  const SectionHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppDimens.pagePadding,
      AppDimens.space2xl,
      AppDimens.pagePadding,
      AppDimens.spaceXl,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: AppTextStyles.eyebrow),
        const SizedBox(height: AppDimens.spaceMd),
        Text(title, style: AppTextStyles.title),
        if (subtitle != null) ...[
          const SizedBox(height: AppDimens.spaceLg),
          Text(subtitle!, style: AppTextStyles.secondary),
        ],
      ],
    ),
  );
}
