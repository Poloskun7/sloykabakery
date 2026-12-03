import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/section_heading.dart';
import '../domain/cafe.dart';
import 'providers/cafes_provider.dart';
import 'widgets/cafes_map.dart';
import 'widgets/cafe_card.dart';

// Tests can replace the native map while exercising the real address screen.
final cafeMapBuilderProvider =
    Provider<Widget Function(List<Cafe>, Cafe?, int)>(
      (ref) =>
          (cafes, selected, resetVersion) => CafesMap(
            cafes: cafes,
            selectedCafe: selected,
            resetVersion: resetVersion,
          ),
    );

class CafesScreen extends ConsumerStatefulWidget {
  const CafesScreen({super.key});
  @override
  ConsumerState<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends ConsumerState<CafesScreen> {
  final _search = TextEditingController();
  int? _selectedId;
  int _mapResetVersion = 0;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openMap(Cafe cafe) async {
    final url = Uri.https('yandex.ru', '/maps/', {
      'pt': '${cafe.longitude},${cafe.latitude}',
      'z': '17',
      'l': 'map',
    });
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      /* The device may have no app that can handle this URL. */
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть Яндекс Карты')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cafes = ref.watch(cafesProvider);
    return RefreshableList(
      onRefresh: ref.read(cafesProvider.notifier).refresh,
      children: [
        SectionHeading(
          eyebrow: 'САНКТ-ПЕТЕРБУРГ',
          title: 'Загляните\nк нам',
          subtitle: cafes.valueOrNull == null
              ? 'Адреса для вкусной паузы'
              : '${cafes.valueOrNull!.length} ${_addressWord(cafes.valueOrNull!.length)} для вкусной паузы',
        ),
        cafes.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Адреса пока недоступны',
            message: 'Попробуйте загрузить их ещё раз.',
            actionLabel: 'Повторить',
            onAction: () => ref.invalidate(cafesProvider),
          ),
          data: (all) {
            final selected = all.where((c) => c.id == _selectedId).firstOrNull;
            final filtered = all
                .where(
                  (c) => c.address.toLowerCase().contains(
                    _search.text.trim().toLowerCase(),
                  ),
                )
                .toList();
            return Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  child: Stack(
                    children: [
                      ref.watch(cafeMapBuilderProvider)(
                        all,
                        selected,
                        _mapResetVersion,
                      ),
                      Positioned(
                        left: AppDimens.spaceMd,
                        bottom: AppDimens.space2xl,
                        child: FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.ink,
                          ),
                          onPressed: () => setState(() {
                            _selectedId = null;
                            _mapResetVersion++;
                          }),
                          icon: const Icon(
                            Icons.map_outlined,
                            size: AppDimens.iconSm,
                          ),
                          label: const Text('Все кофейни'),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppDimens.pagePadding),
                  child: Column(
                    children: [
                      SearchField(
                        controller: _search,
                        hint: 'Улица или бизнес-центр',
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppDimens.spaceLg),
                      if (filtered.isEmpty)
                        const EmptyState(
                          icon: Icons.location_off_outlined,
                          title: 'Адрес не найден',
                          message: 'Попробуйте другое название улицы.',
                        ),
                      for (final cafe in filtered)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimens.spaceMd,
                          ),
                          child: CafeCard(
                            cafe: cafe,
                            selected: cafe.id == _selectedId,
                            onSelect: () =>
                                setState(() => _selectedId = cafe.id),
                            onOpenMap: () => _openMap(cafe),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _addressWord(int count) {
  if (count % 100 >= 11 && count % 100 <= 14) return 'адресов';
  return switch (count % 10) {
    1 => 'адрес',
    2 || 3 || 4 => 'адреса',
    _ => 'адресов',
  };
}
