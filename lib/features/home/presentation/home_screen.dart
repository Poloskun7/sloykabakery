import 'widgets/home_hero.dart';
import 'widgets/home_category_tiles.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/dimens.dart';
import '../../../core/themes/theme.dart';
import '../../menu/presentation/providers/menu_view_model_provider.dart';
import '../../cafes/presentation/providers/cafes_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuViewModelProvider);
    final products = menu.menuData?.products ?? [];
    final photographed = products.where((p) => p.imageUrl?.isNotEmpty ?? false);
    final featured =
        photographed
            .where((p) => p.name.toLowerCase().contains('круассан'))
            .firstOrNull ??
        photographed.firstOrNull;
    final categories = menu.menuData?.categories ?? [];
    final cafes = ref.watch(cafesProvider).valueOrNull;
    return ListView(
      children: [
        HomeHero(featured: featured),
        Padding(
          padding: const EdgeInsets.all(AppDimens.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => context.go('/menu'),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppDimens.spaceSm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Найти свой вкус',
                          style: AppTextStyles.heading,
                        ),
                      ),
                      Icon(Icons.arrow_forward, size: AppDimens.iconHeading),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.spaceLg),
              HomeCategoryTiles(categories: categories),
              const SizedBox(height: AppDimens.spaceLg),
              const Divider(height: 1),
              const SizedBox(height: AppDimens.spaceSm),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  cafes == null
                      ? 'Кофейни в Петербурге'
                      : '${cafes.length} мест для вашей паузы',
                  style: AppTextStyles.label,
                ),
                leading: const Icon(
                  Icons.location_on_outlined,
                  size: AppDimens.iconSm,
                ),
                trailing: const Icon(Icons.north_east),
                onTap: () => context.go('/cafes'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
