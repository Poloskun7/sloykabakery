import 'package:material_ui/material_ui.dart';

class RefreshableList extends StatelessWidget {
  final List<Widget> children;
  final Future<void> Function() onRefresh;
  const RefreshableList({
    super.key,
    required this.children,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async {
      try {
        await onRefresh();
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Не удалось обновить данные. Проверьте интернет и попробуйте ещё раз.',
              ),
            ),
          );
        }
      }
    },
    child: ListView(
      // Pull-to-refresh also works with an empty or short list.
      physics: const AlwaysScrollableScrollPhysics(),
      children: children,
    ),
  );
}
