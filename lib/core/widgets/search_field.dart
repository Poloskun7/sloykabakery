import 'package:material_ui/material_ui.dart';

import '../themes/colors.dart';
import '../themes/dimens.dart';
import '../themes/theme.dart';

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool autofocus;
  const SearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hint,
    this.autofocus = false,
  });
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    autofocus: autofocus,
    style: AppTextStyles.secondary.copyWith(color: AppColors.ink),
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search, size: AppDimens.iconSm),
      suffixIcon: controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Очистить поиск',
              icon: const Icon(Icons.close, size: AppDimens.iconSm),
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            ),
    ),
  );
}
