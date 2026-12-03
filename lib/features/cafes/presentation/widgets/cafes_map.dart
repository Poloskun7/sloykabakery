import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/cafe.dart';

// Use the same Yandex web widget as the HTML reference, including its controls.
// This public embed does not use the native MapKit API key.
Uri cafesMapUri(List<Cafe> cafes, Cafe? selectedCafe) {
  final visible = selectedCafe == null ? cafes : [selectedCafe];
  return Uri.https('yandex.ru', '/map-widget/v1/', {
    'll': selectedCafe == null
        ? '30.333,59.943'
        : '${selectedCafe.longitude},${selectedCafe.latitude}',
    'z': selectedCafe == null ? '11' : '16',
    'pt': visible.map((c) => '${c.longitude},${c.latitude},pm2blm').join('~'),
    'lang': 'ru_RU',
  });
}

class CafesMap extends StatefulWidget {
  final List<Cafe> cafes;
  final Cafe? selectedCafe;
  final int resetVersion;
  const CafesMap({
    super.key,
    required this.cafes,
    this.selectedCafe,
    this.resetVersion = 0,
  });

  @override
  State<CafesMap> createState() => _CafesMapState();
}

class _CafesMapState extends State<CafesMap> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.background)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loading = true;
                _failed = false;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loading = false);
            }
          },
          onWebResourceError: (error) {
            // Failed tiles and optional resources must not hide the entire map.
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                _loading = false;
                _failed = true;
              });
            }
          },
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (!request.isMainFrame ||
                (uri?.scheme == 'https' &&
                    uri?.host == 'yandex.ru' &&
                    uri!.path.startsWith('/map-widget/'))) {
              return NavigationDecision.navigate;
            }
            if (uri != null &&
                ['https', 'http', 'yandexmaps'].contains(uri.scheme)) {
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (_) {
                /* Keep the map open if no external app can handle the link. */
              }
            }
            return NavigationDecision.prevent;
          },
        ),
      );
    _load();
  }

  @override
  void didUpdateWidget(CafesMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (cafesMapUri(oldWidget.cafes, oldWidget.selectedCafe) !=
            cafesMapUri(widget.cafes, widget.selectedCafe) ||
        oldWidget.resetVersion != widget.resetVersion) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _failed = false;
      _loading = true;
    });
    try {
      await _controller.loadRequest(
        cafesMapUri(widget.cafes, widget.selectedCafe),
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppDimens.mapHeight,
    width: double.infinity,
    child: Stack(
      children: [
        WebViewWidget(
          controller: _controller,
          // Panning inside the map should not scroll the surrounding cafe list.
          gestureRecognizers: {
            Factory<OneSequenceGestureRecognizer>(
              () => EagerGestureRecognizer(),
            ),
          },
        ),
        if (_loading) const LinearProgressIndicator(),
        if (_failed)
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.background,
              child: EmptyState(
                icon: Icons.map_outlined,
                title: 'Карта пока недоступна',
                message: 'Проверьте подключение и попробуйте ещё раз.',
                actionLabel: 'Повторить',
                onAction: _load,
              ),
            ),
          ),
      ],
    ),
  );
}
