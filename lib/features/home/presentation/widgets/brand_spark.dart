import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/colors.dart';

class BrandSpark extends StatelessWidget {
  const BrandSpark({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 72,
    child: CustomPaint(painter: _SparkPainter()),
  );
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 4;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + .17;
      canvas.drawLine(
        center,
        center + Offset(math.cos(angle), math.sin(angle)) * (size.width / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter oldDelegate) => false;
}
