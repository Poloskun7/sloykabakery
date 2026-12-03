import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/colors.dart';
import '../../../../core/themes/dimens.dart';

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final String name;
  const ProductImage({super.key, required this.imageUrl, required this.name});
  @override
  Widget build(BuildContext context) {
    Widget placeholder() => ColoredBox(
      color: AppColors.placeholder,
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.space5xl),
        child: Image.asset(
          'assets/image_not_supported_outlined.png',
          fit: BoxFit.contain,
          semanticLabel: 'Фото блюда пока нет',
        ),
      ),
    );
    if (imageUrl == null || imageUrl!.trim().isEmpty) return placeholder();
    return Semantics(
      label: name,
      image: true,
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        fadeInDuration: Duration.zero,
        placeholder: (_, _) => const ColoredBox(color: AppColors.placeholder),
        errorWidget: (_, _, _) => placeholder(),
      ),
    );
  }
}
