import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sloykabakery/core/routing/router.dart';
import 'package:sloykabakery/core/themes/theme.dart';
import 'package:sloykabakery/core/themes/colors.dart';
import 'package:sloykabakery/features/menu/domain/product.dart';
import 'package:sloykabakery/features/menu/domain/category.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';
import 'package:sloykabakery/features/menu/presentation/providers/menu_data_repo_provider.dart';
import 'package:sloykabakery/features/cafes/domain/cafe.dart';
import 'package:sloykabakery/features/cafes/presentation/view_models/cafes_view_model.dart';
import 'package:sloykabakery/features/cafes/presentation/cafes_screen.dart';
import 'package:sloykabakery/features/cafes/presentation/providers/cafes_provider.dart';
import 'package:sloykabakery/features/favorites/presentation/providers/favorites_provider.dart';

import '../testing/fakes/mock_menu_data_repo.dart';
import '../testing/vitrine_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Load the fonts before mounting the first widget tree.
    final font = FontLoader('GolosText');
    for (final weight in [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
      'Black',
    ]) {
      font.addFont(rootBundle.load('assets/fonts/GolosText-$weight.ttf'));
    }
    await font.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  for (final (width, textScale) in [(320.0, 1.0), (390.0, 1.0), (320.0, 2.0)]) {
    testWidgets(
      'Vitrine navigation, search and cafes at width $width, scale $textScale',
      (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = MockMenuDataRepo();
        when(() => repo.getMenuData()).thenAnswer(
          (_) async => MenuData(
            products: [
              Product(
                id: 5,
                categoryId: 1,
                name: 'Круассан с лососем',
                description: 'Свежая выпечка',
                price: 299,
                imageUrl: null,
              ),
              Product(
                id: 7,
                categoryId: 1,
                name: 'Сырники',
                description: '',
                price: 193,
                imageUrl: null,
              ),
              Product(
                id: 90,
                categoryId: 2,
                name: 'Капучино',
                description: '',
                price: 150,
                imageUrl: null,
              ),
            ],
            categories: [
              Category(id: 1, name: 'Завтраки'),
              Category(id: 2, name: 'Кофейное меню'),
            ],
          ),
        );
        final router = createRouter();
        addTearDown(router.dispose);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              menuDataRepoProvider.overrideWithValue(repo),
              favoritesRepoProvider.overrideWithValue(MemoryFavoritesRepo()),
              cafesProvider.overrideWith(_TestCafesViewModel.new),
              cafeMapBuilderProvider.overrideWithValue(
                (cafes, selected, resetVersion) => SizedBox(
                  height: 350,
                  child: Center(
                    child: Text(selected?.address ?? 'Яндекс Карты'),
                  ),
                ),
              ),
            ],
            child: RepaintBoundary(
              key: boundary,
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                theme: appTheme(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!,
                ),
                routerConfig: router,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Слой за\nслоем.'), findsOneWidget);
        await _capture(tester, boundary, 'home-$width');
        for (var i = 0; i < 8; i++) {
          await tester.tap(find.text(i.isEven ? 'Меню' : 'Витрина'));
          await tester.pumpAndSettle();
          expect(router.canPop(), isFalse);
        }
        await tester.tap(find.text('Меню'));
        await tester.pumpAndSettle();
        expect(find.text('01 / 02'), findsOneWidget);
        await _capture(tester, boundary, 'menu-$width');
        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        await _capture(tester, boundary, 'menu-card-$width');
        await tester.ensureVisible(find.byTooltip('Подробнее о блюде'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Подробнее о блюде'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        final dialog = find.byType(Dialog);
        expect(
          find.descendant(of: dialog, matching: find.text('ЗАВТРАКИ')),
          findsOneWidget,
        );
        await _capture(tester, boundary, 'details-$width');
        await tester.tap(find.byTooltip('Закрыть'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Показать весь раздел'));
        await tester.tap(find.text('Показать весь раздел'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        final price = tester.widget<Text>(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('193 ₽'),
          ),
        );
        expect(price.style?.color, AppColors.richPurplishRedColor);
        await _capture(tester, boundary, 'category-$width');
        await tester.tap(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Сырники'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text('ВСЕ БЛЮДА РАЗДЕЛА'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('ЗАВТРАКИ'),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Закрыть'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byType(PageView));
        await tester.drag(find.byType(PageView), const Offset(-300, 0));
        await tester.pumpAndSettle();
        expect(find.text('02 / 02'), findsOneWidget);
        await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'капучино');
        await tester.pumpAndSettle();
        expect(find.text('Капучино'), findsOneWidget);
        expect(find.byType(PageView), findsNothing);
        await tester.enterText(find.byType(TextField), 'xyz');
        await tester.pumpAndSettle();
        expect(find.text('Пока ничего'), findsOneWidget);
        await tester.tap(find.text('Кофейни'));
        await tester.pumpAndSettle();
        expect(find.text('Загляните\nк нам'), findsOneWidget);
        expect(find.text('1 адрес для вкусной паузы'), findsOneWidget);
        await _capture(tester, boundary, 'cafes-$width');
        await tester.ensureVisible(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'unknown');
        await tester.pumpAndSettle();
        expect(find.text('Адрес не найден'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  const output = String.fromEnvironment('SCREENSHOT_DIR');
  if (output.isEmpty) return;
  await tester.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(output).create(recursive: true);
    await File('$output/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

class _TestCafesViewModel extends CafesViewModel {
  @override
  Future<List<Cafe>> build() async => [
    Cafe(
      id: 1,
      address: 'Большой проспект, 10',
      workTime: '09:00–21:00',
      extra: '',
      latitude: 59.9,
      longitude: 30.3,
    ),
  ];
}
