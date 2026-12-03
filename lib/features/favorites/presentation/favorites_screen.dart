import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/dimens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_heading.dart';
import '../../menu/presentation/providers/menu_view_model_provider.dart';
import '../../menu/presentation/widgets/product_grid.dart';
import 'providers/favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(menuViewModelProvider);
    final saved = ref.watch(favoritesProvider);
    final products =
        state.menuData?.products
            .where(
              (p) =>
                  saved.contains(p.favoriteKey) ||
                  saved.contains(p.legacyFavoriteKey),
            )
            .toList() ??
        [];
    return ListView(
      children: [
        const SectionHeading(
          eyebrow: 'ВАШ МАЛЕНЬКИЙ СПИСОК',
          title: 'Любимое',
          subtitle: 'Сохраните то, за чем хочется вернуться.',
        ),
        if (state.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (state.hasError)
          EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Меню пока недоступно',
            message: 'Не удалось загрузить сохранённые блюда.',
            actionLabel: 'Повторить',
            onAction: ref.read(menuViewModelProvider.notifier).loadMenuData,
          )
        else if (products.isEmpty)
          EmptyState(
            icon: Icons.favorite_border,
            title: 'Здесь будет вкусно',
            message: 'Нажмите на сердечко рядом с любимым блюдом.',
            actionLabel: 'Выбрать любимое',
            onAction: () => context.go('/menu'),
          )
        else
          Padding(
            padding: const EdgeInsets.all(AppDimens.pagePadding),
            child: ProductGrid(products: products),
          ),
      ],
    );
  }
}
