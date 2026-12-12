import 'package:flutter/material.dart';

/// Custom crisp vector/3D-shaded illustrations for laundry & clothing items
/// inspired by clean modern laundry e-commerce cards.
class LaundryIllustration extends StatelessWidget {
  final String iconName;
  final double size;

  const LaundryIllustration({
    super.key,
    required this.iconName,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LaundryItemPainter(iconName),
      ),
    );
  }
}

/// Laundry basket with folded blue/white clothes and soap bubbles for the Hero banner.
class HeroLaundryBasketIllustration extends StatelessWidget {
  final double size;

  const HeroLaundryBasketIllustration({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HeroBasketPainter(),
      ),
    );
  }
}

class _LaundryItemPainter extends CustomPainter {
  final String iconName;
  _LaundryItemPainter(this.iconName);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    switch (iconName) {
      case 'bolt':
        _paintWashingMachine(canvas, s);
        break;
      case 'iron':
        _paintSteamIron(canvas, s);
        break;
      case 'footwear':
        _paintSneaker(canvas, s);
        break;
      case 'checkroom':
        _paintShirtOnHanger(canvas, s);
        break;
      case 'bed':
        _paintBedcover(canvas, s);
        break;
      case 'local_laundry_service':
      default:
        _paintFoldedClothes(canvas, s);
        break;
    }
  }

  void _paintSoftShadow(Canvas canvas, double s, double yOffset, double widthFactor) {
    final shadowPaint = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.5, s * yOffset),
        width: s * widthFactor,
        height: s * 0.1,
      ),
      shadowPaint,
    );
  }

  /// 1. Stack of neatly folded shirts & towels (Kiloan Reguler)
  void _paintFoldedClothes(Canvas canvas, double s) {
    _paintSoftShadow(canvas, s, 0.88, 0.72);

    // Bottom layer - Royal blue folded shirt
    final bottomRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.14, s * 0.64, s * 0.72, s * 0.2),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(
      bottomRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bottomRect.outerRect),
    );

    // Middle layer - Sky blue folded towel/shirt
    final midRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.17, s * 0.45, s * 0.66, s * 0.21),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(
      midRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF38BDF8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(midRect.outerRect),
    );

    // Top layer - Crisp white folded shirt with collar detail
    final topRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.2, s * 0.25, s * 0.6, s * 0.22),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(
      topRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFBAE6FD)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(topRect.outerRect),
    );
    canvas.drawRRect(
      topRect,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02,
    );

    // Subtle fold crease lines
    final creasePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = s * 0.02
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.26, s * 0.55), Offset(s * 0.74, s * 0.55), creasePaint);
    canvas.drawLine(Offset(s * 0.22, s * 0.74), Offset(s * 0.78, s * 0.74), creasePaint);

    // Small collar accent on top white shirt
    final collarPath = Path()
      ..moveTo(s * 0.4, s * 0.25)
      ..lineTo(s * 0.5, s * 0.34)
      ..lineTo(s * 0.6, s * 0.25);
    canvas.drawPath(
      collarPath,
      Paint()
        ..color = const Color(0xFF0284C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// 2. Washing machine with water swirl & express sparkle (Kiloan Express)
  void _paintWashingMachine(Canvas canvas, double s) {
    _paintSoftShadow(canvas, s, 0.9, 0.68);

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.18, s * 0.12, s * 0.64, s * 0.74),
      Radius.circular(s * 0.1),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF0F9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bodyRect.outerRect),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025,
    );

    // Top control panel
    final panelRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(s * 0.18, s * 0.12, s * 0.64, s * 0.16),
      topLeft: Radius.circular(s * 0.1),
      topRight: Radius.circular(s * 0.1),
    );
    canvas.drawRRect(panelRect, Paint()..color = const Color(0xFFBAE6FD));

    // Detergent drawer & dial
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.25, s * 0.17, s * 0.18, s * 0.06),
        Radius.circular(s * 0.02),
      ),
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.drawCircle(Offset(s * 0.7, s * 0.2), s * 0.035, Paint()..color = const Color(0xFF0284C7));

    // Outer drum ring
    final center = Offset(s * 0.5, s * 0.56);
    canvas.drawCircle(center, s * 0.21, Paint()..color = const Color(0xFF0284C7));
    canvas.drawCircle(center, s * 0.165, Paint()..color = const Color(0xFF38BDF8));

    // Water wave inside drum
    final wavePath = Path()
      ..moveTo(s * 0.34, s * 0.57)
      ..quadraticBezierTo(s * 0.43, s * 0.52, s * 0.5, s * 0.57)
      ..quadraticBezierTo(s * 0.57, s * 0.62, s * 0.66, s * 0.56)
      ..arcTo(
        Rect.fromCircle(center: center, radius: s * 0.16),
        0.05,
        3.0,
        false,
      )
      ..close();
    canvas.drawPath(wavePath, Paint()..color = const Color(0xFF0369A1));

    // Express amber bolt badge on top-right
    final boltPath = Path()
      ..moveTo(s * 0.78, s * 0.14)
      ..lineTo(s * 0.71, s * 0.26)
      ..lineTo(s * 0.77, s * 0.26)
      ..lineTo(s * 0.73, s * 0.36)
      ..lineTo(s * 0.85, s * 0.23)
      ..lineTo(s * 0.79, s * 0.23)
      ..close();
    canvas.drawPath(boltPath, Paint()..color = const Color(0xFFF97316));
  }

  /// 3. Modern Steam Iron (Setrika Saja)
  void _paintSteamIron(Canvas canvas, double s) {
    _paintSoftShadow(canvas, s, 0.84, 0.72);

    // Handle arch
    final handlePath = Path()
      ..moveTo(s * 0.24, s * 0.56)
      ..cubicTo(s * 0.28, s * 0.26, s * 0.62, s * 0.26, s * 0.74, s * 0.44)
      ..lineTo(s * 0.63, s * 0.46)
      ..cubicTo(s * 0.54, s * 0.36, s * 0.36, s * 0.36, s * 0.34, s * 0.56)
      ..close();
    canvas.drawPath(
      handlePath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(0, 0, s, s)),
    );

    // Iron body
    final bodyPath = Path()
      ..moveTo(s * 0.14, s * 0.7)
      ..lineTo(s * 0.84, s * 0.7)
      ..quadraticBezierTo(s * 0.84, s * 0.54, s * 0.64, s * 0.46)
      ..lineTo(s * 0.3, s * 0.52)
      ..quadraticBezierTo(s * 0.18, s * 0.55, s * 0.14, s * 0.7)
      ..close();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFBAE6FD)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, s * 0.45, s, s * 0.3)),
    );
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02,
    );

    // Soleplate
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.12, s * 0.69, s * 0.74, s * 0.08),
        Radius.circular(s * 0.04),
      ),
      Paint()..color = const Color(0xFF0369A1),
    );

    // Steam puffs
    final steamPaint = Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.7);
    canvas.drawCircle(Offset(s * 0.22, s * 0.32), s * 0.045, steamPaint);
    canvas.drawCircle(Offset(s * 0.15, s * 0.4), s * 0.03, steamPaint);
  }

  /// 4. Clean White & Blue Sneaker (Cuci Sepatu)
  void _paintSneaker(Canvas canvas, double s) {
    _paintSoftShadow(canvas, s, 0.82, 0.76);

    // Upper shoe body
    final shoePath = Path()
      ..moveTo(s * 0.16, s * 0.65)
      ..lineTo(s * 0.16, s * 0.42)
      ..quadraticBezierTo(s * 0.26, s * 0.48, s * 0.38, s * 0.34)
      ..lineTo(s * 0.46, s * 0.38)
      ..quadraticBezierTo(s * 0.62, s * 0.52, s * 0.84, s * 0.56)
      ..quadraticBezierTo(s * 0.88, s * 0.62, s * 0.84, s * 0.68)
      ..lineTo(s * 0.16, s * 0.68)
      ..close();
    canvas.drawPath(
      shoePath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFBAE6FD)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, s * 0.3, s, s * 0.4)),
    );
    canvas.drawPath(
      shoePath,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02,
    );

    // Blue side stripe / heel accent
    final stripePath = Path()
      ..moveTo(s * 0.22, s * 0.65)
      ..lineTo(s * 0.32, s * 0.48)
      ..lineTo(s * 0.42, s * 0.52)
      ..lineTo(s * 0.34, s * 0.65)
      ..close();
    canvas.drawPath(stripePath, Paint()..color = const Color(0xFF0284C7));

    // White midsole
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.14, s * 0.66, s * 0.73, s * 0.1),
        Radius.circular(s * 0.05),
      ),
      Paint()..color = const Color(0xFF0284C7),
    );

    // Laces
    final lacePaint = Paint()
      ..color = const Color(0xFF0369A1)
      ..strokeWidth = s * 0.024
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.44, s * 0.41), Offset(s * 0.5, s * 0.39), lacePaint);
    canvas.drawLine(Offset(s * 0.51, s * 0.46), Offset(s * 0.57, s * 0.44), lacePaint);
    canvas.drawLine(Offset(s * 0.58, s * 0.51), Offset(s * 0.64, s * 0.49), lacePaint);
  }

  /// 5. Crisp Light-Blue Dress Shirt on Hanger (Dry Clean Jas / Kemeja)
  void _paintShirtOnHanger(Canvas canvas, double s) {
    _paintSoftShadow(canvas, s, 0.9, 0.62);

    // Hanger hook
    final hookPath = Path()
      ..moveTo(s * 0.5, s * 0.23)
      ..lineTo(s * 0.5, s * 0.17)
      ..arcTo(
        Rect.fromCircle(center: Offset(s * 0.53, s * 0.14), radius: s * 0.04),
        3.14,
        3.14,
        false,
      );
    canvas.drawPath(
      hookPath,
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.028
        ..strokeCap = StrokeCap.round,
    );

    // Hanger shoulders
    final hangerPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.03
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.5, s * 0.22), Offset(s * 0.26, s * 0.34), hangerPaint);
    canvas.drawLine(Offset(s * 0.5, s * 0.22), Offset(s * 0.74, s * 0.34), hangerPaint);

    // Shirt / Blazer silhouette
    final shirtPath = Path()
      ..moveTo(s * 0.39, s * 0.27)
      ..lineTo(s * 0.18, s * 0.36)
      ..lineTo(s * 0.13, s * 0.65)
      ..lineTo(s * 0.26, s * 0.67)
      ..lineTo(s * 0.29, s * 0.46)
      ..lineTo(s * 0.29, s * 0.84)
      ..lineTo(s * 0.71, s * 0.84)
      ..lineTo(s * 0.71, s * 0.46)
      ..lineTo(s * 0.74, s * 0.67)
      ..lineTo(s * 0.87, s * 0.65)
      ..lineTo(s * 0.82, s * 0.36)
      ..lineTo(s * 0.61, s * 0.27)
      ..close();

    canvas.drawPath(
      shirtPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFBAE6FD), Color(0xFF38BDF8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, s * 0.25, s, s * 0.6)),
    );
    canvas.drawPath(
      shirtPath,
      Paint()
        ..color = const Color(0xFF0284C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..strokeJoin = StrokeJoin.round,
    );

    // Collar flaps
    final leftCollar = Path()
      ..moveTo(s * 0.39, s * 0.27)
      ..lineTo(s * 0.5, s * 0.35)
      ..lineTo(s * 0.43, s * 0.42)
      ..close();
    final rightCollar = Path()
      ..moveTo(s * 0.61, s * 0.27)
      ..lineTo(s * 0.5, s * 0.35)
      ..lineTo(s * 0.57, s * 0.42)
      ..close();
    final collarPaint = Paint()..color = const Color(0xFF0284C7);
    canvas.drawPath(leftCollar, collarPaint);
    canvas.drawPath(rightCollar, collarPaint);

    // Placket line & buttons
    canvas.drawLine(
      Offset(s * 0.5, s * 0.35),
      Offset(s * 0.5, s * 0.83),
      Paint()
        ..color = const Color(0xFF0284C7).withValues(alpha: 0.5)
        ..strokeWidth = s * 0.018,
    );
    for (final y in [0.48, 0.6, 0.72]) {
      canvas.drawCircle(Offset(s * 0.5, s * y), s * 0.02, Paint()..color = const Color(0xFF0369A1));
    }

    // Pocket
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.56, s * 0.48, s * 0.1, s * 0.11),
        Radius.circular(s * 0.02),
      ),
      Paint()
        ..color = const Color(0xFF0284C7).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018,
    );
  }

  /// 6. Thick Folded Duvet / Bedcover (Cuci Selimut / Bed Cover)
  void _paintBedcover(Canvas canvas, double s) {
    _paintSoftShadow(canvas, s, 0.87, 0.78);

    // Bottom thick duvet fold
    final bottom = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.12, s * 0.52, s * 0.76, s * 0.28),
      Radius.circular(s * 0.1),
    );
    canvas.drawRRect(
      bottom,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bottom.outerRect),
    );

    // Top fluffy white duvet fold
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.15, s * 0.28, s * 0.7, s * 0.28),
      Radius.circular(s * 0.1),
    );
    canvas.drawRRect(
      top,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFBAE6FD)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(top.outerRect),
    );
    canvas.drawRRect(
      top,
      Paint()
        ..color = const Color(0xFFBAE6FD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02,
    );

    // Quilted stitch lines
    final stitchPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = s * 0.02
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.35, s * 0.35), Offset(s * 0.35, s * 0.49), stitchPaint);
    canvas.drawLine(Offset(s * 0.5, s * 0.35), Offset(s * 0.5, s * 0.49), stitchPaint);
    canvas.drawLine(Offset(s * 0.65, s * 0.35), Offset(s * 0.65, s * 0.49), stitchPaint);
  }

  @override
  bool shouldRepaint(covariant _LaundryItemPainter oldDelegate) =>
      oldDelegate.iconName != iconName;
}

class _HeroBasketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;

    // Soft glow behind basket
    canvas.drawCircle(
      Offset(s * 0.5, s * 0.52),
      s * 0.42,
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );

    // Folded clothes peeking out of basket
    final shirt1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.24, s * 0.24, s * 0.48, s * 0.18),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(shirt1, Paint()..color = const Color(0xFFBAE6FD));

    final shirt2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.2, s * 0.34, s * 0.56, s * 0.2),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(shirt2, Paint()..color = Colors.white);

    // Laundry basket body
    final basketPath = Path()
      ..moveTo(s * 0.16, s * 0.48)
      ..lineTo(s * 0.84, s * 0.48)
      ..lineTo(s * 0.76, s * 0.84)
      ..quadraticBezierTo(s * 0.5, s * 0.88, s * 0.24, s * 0.84)
      ..close();
    canvas.drawPath(
      basketPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFEDD5), Color(0xFFF97316)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, s * 0.48, s, s * 0.4)),
    );

    // Basket rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.13, s * 0.45, s * 0.74, s * 0.07),
        Radius.circular(s * 0.035),
      ),
      Paint()..color = const Color(0xFFFFEDD5),
    );

    // Basket weave lines
    final weavePaint = Paint()
      ..color = const Color(0xFFF97316).withValues(alpha: 0.45)
      ..strokeWidth = s * 0.02
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.24, s * 0.6), Offset(s * 0.76, s * 0.6), weavePaint);
    canvas.drawLine(Offset(s * 0.26, s * 0.71), Offset(s * 0.74, s * 0.71), weavePaint);

    // Floating soap bubbles
    final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
    final bubbleStroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.015;
    for (final b in [
      Offset(s * 0.18, s * 0.24),
      Offset(s * 0.82, s * 0.28),
      Offset(s * 0.76, s * 0.14),
    ]) {
      final r = s * 0.055;
      canvas.drawCircle(b, r, bubblePaint);
      canvas.drawCircle(b, r, bubbleStroke);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


/// Rounded blue app icon with washing machine for Splash & Branding.
class AppBrandLogo extends StatelessWidget {
  final double size;

  const AppBrandLogo({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B8DF2), Color(0xFF2575E6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2575E6).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LaundryIllustration(
        iconName: 'bolt',
        size: size * 0.72,
      ),
    );
  }
}

/// Washing machine with emerald checkmark badge for Order Success screen.
class OrderSuccessIllustration extends StatelessWidget {
  final double size;

  const OrderSuccessIllustration({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.88,
            height: size * 0.88,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF3FF),
              shape: BoxShape.circle,
            ),
          ),
          LaundryIllustration(iconName: 'bolt', size: size * 0.74),
          Positioned(
            right: size * 0.08,
            bottom: size * 0.1,
            child: Container(
              width: size * 0.32,
              height: size * 0.32,
              decoration: BoxDecoration(
                color: const Color(0xFF16A37A),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF16A37A).withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: size * 0.18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
