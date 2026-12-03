import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';

Future<T?> showMenuDialog<T>(BuildContext context, Widget child) {
  return showDialog<T>(
    context: context,
    barrierColor: AppColors.dialogBarrier,
    builder: (context) => BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: Dialog(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.spaceMd),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppDimens.dialogMaxWidth,
            maxHeight:
                MediaQuery.sizeOf(context).height * .9 -
                MediaQuery.paddingOf(context).vertical,
          ),
          child: Stack(
            children: [
              SingleChildScrollView(child: child),
              Positioned(
                top: AppDimens.spaceMd,
                right: AppDimens.spaceMd,
                child: IconButton.filled(
                  tooltip: 'Закрыть',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.ink,
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
