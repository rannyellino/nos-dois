import 'package:material_ui/material_ui.dart';

/// Símbolo da marca (dois laços entrelaçados num quadrado coral suave), desenhado no próprio app para acompanhar o
/// tema claro/escuro sem depender de imagem ou pacote de SVG.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Nós Dois',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _BrandPainter(background: scheme.secondaryContainer, stroke: scheme.secondary)),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  _BrandPainter({required this.background, required this.stroke});

  final Color background;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.3)),
      Paint()..color = background,
    );
    final paint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.05;
    // Dois laços inclinados, um ao lado do outro, se cruzando no meio.
    for (final dx in [-0.1, 0.1]) {
      canvas.save();
      canvas.translate(s * (0.5 + dx), s * 0.5);
      canvas.rotate(-0.61);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: s * 0.38, height: s * 0.33),
          Radius.circular(s * 0.16),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BrandPainter old) => old.background != background || old.stroke != stroke;
}
