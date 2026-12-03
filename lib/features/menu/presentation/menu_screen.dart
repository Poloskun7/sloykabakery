import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/section_heading.dart';
import 'providers/menu_view_model_provider.dart';
import 'widgets/product_carousel.dart';
import 'widgets/product_grid.dart';
import 'widgets/category_products_dialog.dart';

class MenuScreen extends ConsumerStatefulWidget {
  final int? initialCategoryId;
  final bool autofocus;
  const MenuScreen({super.key, this.initialCategoryId, this.autofocus = false});
  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final _search = TextEditingController();
  @override
  void initState() {
    super.initState();
    _selectInitialCategory();
  }

  @override
  void didUpdateWidget(MenuScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategoryId != widget.initialCategoryId) {
      _selectInitialCategory();
    }
  }

  void _selectInitialCategory() {
    if (widget.initialCategoryId != null) {
      Future.microtask(() {
        if (mounted) {
          ref
              .read(menuViewModelProvider.notifier)
              .selectCategory(widget.initialCategoryId!);
        }
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(menuViewModelProvider);
    final model = ref.read(menuViewModelProvider.notifier);
    final query = _search.text.trim().toLowerCase();
    final categories = model.getCategories();
    final selected = categories
        .where((c) => c.id == state.selectedCategoryId)
        .firstOrNull;
    final products = query.isEmpty
        ? model.getProductsByCategory()
        : state.menuData?.products
                  .where((p) => p.name.toLowerCase().contains(query))
                  .toList() ??
              [];
    return RefreshableList(
      onRefresh: model.refresh,
      children: [
        const SectionHeading(
          eyebrow: 'ЧТО ВАМ СЕГОДНЯ ПО ДУШЕ?',
          title: 'Меню',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.pagePadding,
          ),
          child: SearchField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            hint: 'Найти блюдо или кофе',
            autofocus: widget.autofocus,
          ),
        ),
        const SizedBox(height: AppDimens.spaceXl),
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.all(AppDimens.space5xl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.hasError)
          EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Меню пока недоступно',
            message: 'Проверьте подключение и попробуйте ещё раз.',
            actionLabel: 'Повторить',
            onAction: model.loadMenuData,
          )
        else ...[
          if (query.isEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.pagePadding,
              ),
              child: Row(
                children: categories
                    .map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(
                          right: AppDimens.spaceSm,
                        ),
                        child: ChoiceChip(
                          label: Text(c.name),
                          selected: c.id == state.selectedCategoryId,
                          showCheckmark: false,
                          selectedColor: AppColors.richPurplishRedColor,
                          backgroundColor: AppColors.chip,
                          labelStyle: AppTextStyles.label.copyWith(
                            color: c.id == state.selectedCategoryId
                                ? AppColors.surface
                                : AppColors.ink,
                          ),
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          onSelected: (_) {
                            model.selectCategory(c.id);
                          },
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.pagePadding,
              AppDimens.spaceXs,
              AppDimens.pagePadding,
              AppDimens.pagePadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        query.isEmpty
                            ? selected?.name ?? 'Меню'
                            : 'Нашлось для вас',
                        style: AppTextStyles.heading,
                      ),
                    ),
                    Text(
                      '${products.length} поз.',
                      style: AppTextStyles.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.spaceLg),
                if (products.isEmpty)
                  const EmptyState(
                    icon: Icons.search,
                    title: 'Пока ничего',
                    message: 'Попробуйте другое название блюда.',
                  )
                else if (query.isNotEmpty)
                  ProductGrid(products: products)
                else
                  ProductCarousel(
                    key: ValueKey((state.selectedCategoryId, state.menuData)),
                    products: products,
                    categoryName: selected?.name ?? '',
                  ),
                if (query.isEmpty && products.isNotEmpty) ...[
                  const SizedBox(height: AppDimens.spaceLg),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => showCategoryProducts(
                        context,
                        selected?.name ?? 'Меню',
                        products,
                      ),
                      child: const Row(
                        children: [
                          Expanded(child: Text('Показать весь раздел')),
                          SizedBox(width: AppDimens.spaceSm),
                          Icon(Icons.grid_view),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppDimens.space3xl),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
