import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sloykabakery/core/exceptions.dart';
import 'package:sloykabakery/features/menu/data/repositories/menu_data_repo.dart';
import 'package:sloykabakery/features/menu/domain/category.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';
import 'package:sloykabakery/features/menu/domain/product.dart';

class MenuState {
  final bool isLoading;
  final MenuData? menuData;
  final int? selectedCategoryId;
  final AppException? error;

  const MenuState._({
    this.isLoading = false,
    this.menuData,
    this.selectedCategoryId,
    this.error,
  });

  const MenuState.loading() : this._(isLoading: true);
  const MenuState.data(MenuData menuData, {required int selectedCategoryId})
    : this._(menuData: menuData, selectedCategoryId: selectedCategoryId);
  const MenuState.error(AppException e) : this._(error: e);

  bool get hasError => error != null;
}

class MenuViewModel extends StateNotifier<MenuState> {
  final MenuDataRepo repository;
  int? _requestedCategoryId;

  MenuViewModel({required this.repository}) : super(const MenuState.loading()) {
    loadMenuData();
  }

  Future<void>? _pendingLoad;

  Future<void> loadMenuData() => _load();
  Future<void> refresh() => _load(refresh: true);

  Future<void> _load({bool refresh = false}) {
    // Repeated refresh gestures share the in-flight request.
    return _pendingLoad ??= _fetch(refresh: refresh).whenComplete(() {
      _pendingLoad = null;
    });
  }

  Future<void> _fetch({required bool refresh}) async {
    if (!refresh || state.menuData == null) state = const MenuState.loading();
    try {
      final menuData = refresh
          ? await repository.getMenuData(allowCache: false)
          : await repository.getMenuData();
      if (!mounted) return;
      final selectedId = _requestedCategoryId ?? state.selectedCategoryId;
      final firstCategoryId = menuData.categories.firstOrNull?.id ?? -1;
      state = MenuState.data(
        menuData,
        selectedCategoryId: menuData.categories.any((c) => c.id == selectedId)
            ? selectedId!
            : firstCategoryId,
      );
    } catch (error) {
      if (!mounted) return;
      final exception = error is AppException
          ? error
          : const AppException('Failed to load menu data');
      if (state.menuData == null) state = MenuState.error(exception);
      // Keep the visible menu and let the refresh control report the failure.
      if (refresh) throw exception;
    }
  }

  void selectCategory(int categoryId) {
    _requestedCategoryId = categoryId;
    final current = state;
    if (current.menuData != null &&
        current.menuData!.categories.any((c) => c.id == categoryId)) {
      state = MenuState.data(current.menuData!, selectedCategoryId: categoryId);
    }
  }

  List<Category> getCategories() {
    return state.menuData?.categories.toList() ?? [];
  }

  List<Product> getProductsByCategory() {
    final menuData = state.menuData;
    final selectedId = state.selectedCategoryId;
    if (menuData == null || selectedId == null) return [];
    final products = menuData.products.where((p) => p.categoryId == selectedId);
    // Start the showcase with existing photos; keep API order within each group.
    return [
      ...products.where((p) => p.imageUrl?.isNotEmpty ?? false),
      ...products.where((p) => p.imageUrl?.isEmpty ?? true),
    ];
  }
}
