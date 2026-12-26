import 'package:material_ui/material_ui.dart';

import '../rules/oil_sort_rules.dart';

const oilPaint = <OilColor, Color>{
  OilColor.amber: Color(0xFFFFB703),
  OilColor.teal: Color(0xFF2A9D8F),
  OilColor.coral: Color(0xFFE76F51),
  OilColor.indigo: Color(0xFF3D5A80),
};

class LanternView extends StatelessWidget {
  const LanternView({
    super.key,
    required this.lantern,
    required this.selected,
    required this.hinted,
    required this.onTap,
  });

  final Lantern lantern;
  final bool selected;
  final bool hinted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: lantern.isEmpty
          ? 'Empty paper lantern'
          : 'Paper lantern with ${lantern.layers.length} layers',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          transform: Matrix4.translationValues(0, selected ? -10 : 0, 0),
          width: 86,
          height: 168,
          child: CustomPaint(
            painter: _LanternPainter(
              lantern: lantern,
              selected: selected,
              hinted: hinted,
            ),
          ),
        ),
      ),
    );
  }
}

class _LanternPainter extends CustomPainter {
  _LanternPainter({
    required this.lantern,
    required this.selected,
    required this.hinted,
  });

  final Lantern lantern;
  final bool selected;
  final bool hinted;

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..color = const Color(0x66FFD27A)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.58),
        width: size.width * 0.9,
        height: size.height * 0.7,
      ),
      glow,
    );

    final cord = Paint()
      ..color = const Color(0xFF8C3A2F)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, 18),
      cord,
    );

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(10, 28, size.width - 20, size.height - 52),
      const Radius.circular(18),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFF8E8C8));

    canvas.save();
    canvas.clipRRect(body);
    final inner = body.outerRect.deflate(6);
    final layerHeight = inner.height / lantern.capacity;
    for (var i = 0; i < lantern.layers.length; i++) {
      final color = oilPaint[lantern.layers[i]]!;
      final top = inner.bottom - layerHeight * (i + 1);
      final rect = Rect.fromLTWH(inner.left, top, inner.width, layerHeight + 0.5);
      canvas.drawRect(rect, Paint()..color = color);
      canvas.drawRect(
        Rect.fromLTWH(inner.left, top, inner.width * 0.28, layerHeight),
        Paint()..color = Colors.white.withValues(alpha: 0.22),
      );
    }
    canvas.restore();

    final rib = Paint()
      ..color = const Color(0x668C5A32)
      ..strokeWidth = 1.2;
    for (var i = 1; i < 4; i++) {
      final x = body.left + body.width * i / 4;
      canvas.drawLine(Offset(x, body.top + 8), Offset(x, body.bottom - 8), rib);
    }

    final rim = Paint()
      ..color = selected || hinted
          ? const Color(0xFFFFE08A)
          : const Color(0xFFB85C38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected || hinted ? 3.5 : 2.4;
    canvas.drawRRect(body, rim);

    final cap = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, 26),
        width: 36,
        height: 12,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(cap, Paint()..color = const Color(0xFF9C3B2E));

    final base = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 16),
        width: 42,
        height: 10,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(base, Paint()..color = const Color(0xFF9C3B2E));
  }

  @override
  bool shouldRepaint(covariant _LanternPainter oldDelegate) {
    return oldDelegate.selected != selected ||
        oldDelegate.hinted != hinted ||
        oldDelegate.lantern.layers.join() != lantern.layers.join();
  }
}

class NightFestivalBackdrop extends StatelessWidget {
  const NightFestivalBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF14213D), Color(0xFF1D3557), Color(0xFF3D2B1F)],
        ),
      ),
      child: CustomPaint(
        painter: _StarsPainter(),
        child: child,
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xCCFFE8B0);
    const spots = <Offset>[
      Offset(0.12, 0.08),
      Offset(0.28, 0.16),
      Offset(0.46, 0.07),
      Offset(0.63, 0.13),
      Offset(0.81, 0.09),
      Offset(0.9, 0.2),
      Offset(0.18, 0.28),
      Offset(0.72, 0.26),
    ];
    for (final spot in spots) {
      canvas.drawCircle(
        Offset(spot.dx * size.width, spot.dy * size.height),
        1.6,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
