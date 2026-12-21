import 'package:flutter/material.dart';

import '../../theme/korsan_temasi.dart';

/// Tek bir hazine sandığının vektörel çizimi (kartlar için).
class PirateChestIcon extends StatelessWidget {
  const PirateChestIcon({
    super.key,
    required this.isPlayable,
    this.accentColor,
    this.size = 46,
  });

  final bool isPlayable;
  final Color? accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size * 1.22, size),
      painter: _MiniChestPainter(
        isPlayable: isPlayable,
        accentColor: accentColor ?? PirateColors.goldBright,
      ),
    );
  }
}

class _MiniChestPainter extends CustomPainter {
  _MiniChestPainter({
    required this.isPlayable,
    required this.accentColor,
  });

  final bool isPlayable;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final woodBody = Paint()
      ..color = isPlayable ? const Color(0xFF7A4924) : const Color(0xFF3A2D24);
    final woodLid = Paint()
      ..color = isPlayable ? const Color(0xFF965A2C) : const Color(0xFF47372C);
    final metalTrim = Paint()
      ..color = isPlayable ? accentColor : const Color(0xFF6B7280);
    final outline = Paint()
      ..color = isPlayable ? const Color(0xFF2A160B) : const Color(0xFF1F2937)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // Gölge
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.93),
        width: w * 0.78,
        height: h * 0.12,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );

    // Alt gövde
    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.1, h * 0.44, w * 0.8, h * 0.46),
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, woodBody);

    // Oynanabilir sandıkta aralıklı kapak içinden parlayan altınlar
    if (isPlayable) {
      final glowPaint = Paint()
        ..color = PirateColors.goldBright.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.14, h * 0.36, w * 0.72, h * 0.12),
        glowPaint,
      );

      final coinPaint = Paint()..color = PirateColors.goldBright;
      final coinStroke = Paint()
        ..color = const Color(0xFFB47812)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      for (final cx in [0.27, 0.42, 0.57, 0.72]) {
        final center = Offset(w * cx, h * 0.42);
        canvas.drawCircle(center, w * 0.085, coinPaint);
        canvas.drawCircle(center, w * 0.085, coinStroke);
      }
    }

    // Üst kavisli kapak
    final lidTop = isPlayable ? h * 0.12 : h * 0.18;
    final lidBottom = isPlayable ? h * 0.40 : h * 0.45;
    final lidRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.08, lidTop, w * 0.84, lidBottom - lidTop),
      topLeft: const Radius.circular(14),
      topRight: const Radius.circular(14),
      bottomLeft: const Radius.circular(3),
      bottomRight: const Radius.circular(3),
    );
    canvas.drawRRect(lidRect, woodLid);

    // Pirinç/demir dikey kuşaklar
    final leftStrap = Rect.fromLTWH(w * 0.24, lidTop + 1, w * 0.08, h * 0.90 - lidTop - 1);
    final rightStrap = Rect.fromLTWH(w * 0.68, lidTop + 1, w * 0.08, h * 0.90 - lidTop - 1);
    canvas.drawRect(leftStrap, metalTrim);
    canvas.drawRect(rightStrap, metalTrim);

    // Yatay kenar şeridi
    canvas.drawRect(
      Rect.fromLTWH(w * 0.08, lidBottom - h * 0.04, w * 0.84, h * 0.07),
      metalTrim,
    );

    // Kilit / toka plakası
    final lockRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, lidBottom + h * 0.03),
        width: w * 0.18,
        height: h * 0.18,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(lockRect, metalTrim);
    canvas.drawRRect(lockRect, outline);
    canvas.drawCircle(
      Offset(w * 0.5, lidBottom + h * 0.03),
      w * 0.032,
      Paint()..color = const Color(0xFF1F160E),
    );

    // Çerçeve konturları
    canvas.drawRRect(bodyRect, outline);
    canvas.drawRRect(lidRect, outline);
  }

  @override
  bool shouldRepaint(covariant _MiniChestPainter oldDelegate) =>
      oldDelegate.isPlayable != isPlayable ||
      oldDelegate.accentColor != accentColor;
}

/// "Neden bu sandık?" ekranı altındaki açık hazine sandığı ve sikkeler illüstrasyonu.
class OpenTreasureIllustration extends StatelessWidget {
  const OpenTreasureIllustration({super.key, this.height = 104});

  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * 1.9, height),
      painter: _OpenChestPainter(),
    );
  }
}

class _OpenChestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final darkWood = Paint()..color = const Color(0xFF6B3E1E);
    final midWood = Paint()..color = const Color(0xFF8C5329);
    final interior = Paint()..color = const Color(0xFF331C0D);
    final brass = Paint()..color = PirateColors.goldWarm;
    final coinGold = Paint()..color = PirateColors.goldBright;
    final coinEdge = Paint()
      ..color = const Color(0xFF9F6A0D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final outline = Paint()
      ..color = const Color(0xFF201107)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    // Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.48, h * 0.90),
        width: w * 0.84,
        height: h * 0.14,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );

    // Arkaya açılmış kapak
    final openLid = Path()
      ..moveTo(w * 0.14, h * 0.44)
      ..lineTo(w * 0.22, h * 0.14)
      ..quadraticBezierTo(w * 0.42, h * 0.04, w * 0.56, h * 0.16)
      ..lineTo(w * 0.52, h * 0.46)
      ..close();
    canvas.drawPath(openLid, midWood);
    canvas.drawPath(openLid, outline);

    // Sandık iç boşluğu
    final cavity = Path()
      ..moveTo(w * 0.14, h * 0.44)
      ..lineTo(w * 0.52, h * 0.44)
      ..lineTo(w * 0.48, h * 0.58)
      ..lineTo(w * 0.18, h * 0.58)
      ..close();
    canvas.drawPath(cavity, interior);

    // Sandık içinden taşan altın yığını
    final coinsInChest = <Offset>[
      Offset(w * 0.23, h * 0.45),
      Offset(w * 0.30, h * 0.41),
      Offset(w * 0.37, h * 0.43),
      Offset(w * 0.44, h * 0.45),
      Offset(w * 0.28, h * 0.49),
      Offset(w * 0.35, h * 0.48),
      Offset(w * 0.41, h * 0.49),
    ];
    for (final c in coinsInChest) {
      canvas.drawCircle(c, h * 0.085, coinGold);
      canvas.drawCircle(c, h * 0.085, coinEdge);
    }

    // Ön gövde
    final frontBox = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.14, h * 0.48, w * 0.38, h * 0.38),
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    );
    canvas.drawRRect(frontBox, darkWood);

    // Ön gövde pirinç şeritler ve kilit
    canvas.drawRect(Rect.fromLTWH(w * 0.14, h * 0.48, w * 0.38, h * 0.06), brass);
    canvas.drawRect(Rect.fromLTWH(w * 0.21, h * 0.48, w * 0.045, h * 0.38), brass);
    canvas.drawRect(Rect.fromLTWH(w * 0.40, h * 0.48, w * 0.045, h * 0.38), brass);
    final lock = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.33, h * 0.54), width: w * 0.07, height: h * 0.12),
      const Radius.circular(3),
    );
    canvas.drawRRect(lock, brass);
    canvas.drawRRect(lock, outline);
    canvas.drawRRect(frontBox, outline);

    // Dışarı taşmış altın sikke yığınları (sağ tarafta)
    void drawCoinStack(double cx, double bottomY, int count) {
      for (var i = 0; i < count; i++) {
        final y = bottomY - i * h * 0.07;
        final oval = Rect.fromCenter(
          center: Offset(cx, y),
          width: w * 0.12,
          height: h * 0.09,
        );
        canvas.drawOval(oval, coinGold);
        canvas.drawOval(oval, coinEdge);
      }
    }

    drawCoinStack(w * 0.65, h * 0.80, 3);
    drawCoinStack(w * 0.77, h * 0.83, 2);
    drawCoinStack(w * 0.58, h * 0.84, 1);

    // Parıltı yıldızları
    final sparkle = Paint()
      ..color = PirateColors.goldBright
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final s in [Offset(w * 0.34, h * 0.25), Offset(w * 0.72, h * 0.46)]) {
      canvas.drawLine(Offset(s.dx - 5, s.dy), Offset(s.dx + 5, s.dy), sparkle);
      canvas.drawLine(Offset(s.dx, s.dy - 5), Offset(s.dx, s.dy + 5), sparkle);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
