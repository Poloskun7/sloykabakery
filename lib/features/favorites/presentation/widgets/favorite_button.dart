import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../menu/domain/product.dart';
import '../providers/favorites_provider.dart';

class FavoriteButton extends ConsumerWidget {
  final Product product;
  final bool expanded;
  const FavoriteButton({
    super.key,
    required this.product,
    this.expanded = false,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      favoritesProvider.select(
        (keys) =>
            keys.contains(product.favoriteKey) ||
            keys.contains(product.legacyFavoriteKey),
      ),
    );
    Future<void> toggle() async {
      try {
        await ref.read(favoritesProvider.notifier).toggle(product);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Не удалось сохранить избранное. Попробуйте ещё раз.',
              ),
            ),
          );
        }
      }
    }

    if (expanded) {
      return FilledButton.icon(
        onPressed: toggle,
        icon: Icon(
          saved ? Icons.favorite : Icons.favorite_border,
          size: AppDimens.iconSm,
        ),
        label: Text(saved ? 'Убрать из избранного' : 'Сохранить в избранное'),
      );
    }
    return IconButton.filled(
      tooltip: saved ? 'Удалить из избранного' : 'Добавить в избранное',
      isSelected: saved,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: saved ? AppColors.richPurplishRedColor : AppColors.ink,
        minimumSize: const Size.square(AppDimens.tapTarget),
      ),
      icon: const Icon(Icons.favorite_border, size: AppDimens.iconMd),
      selectedIcon: const Icon(Icons.favorite, size: AppDimens.iconMd),
      onPressed: toggle,
    );
  }
}
