import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/korsan_temasi.dart';

/// 100 sandığa kadar tüm kalan sandıkları kuşbakışı gösteren ve
/// dokunarak/sürükleyerek istenen konuma zıplamayı sağlayan Altın Mini-Haritası.
class GoldMinimap extends StatefulWidget {
  const GoldMinimap({
    super.key,
    required this.chests,
    required this.maxGold,
    required this.scrollController,
    required this.itemExtent,
    required this.onJumpToLeft,
    required this.onJumpToRight,
  });

  final List<int> chests;
  final int maxGold;
  final ScrollController scrollController;
  final double itemExtent;
  final VoidCallback onJumpToLeft;
  final VoidCallback onJumpToRight;

  @override
  State<GoldMinimap> createState() => _GoldMinimapState();
}

class _GoldMinimapState extends State<GoldMinimap> {
  double _startFraction = 0.0;
  double _endFraction = 1.0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_syncViewport);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncViewport());
  }

  @override
  void didUpdateWidget(covariant GoldMinimap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_syncViewport);
      widget.scrollController.addListener(_syncViewport);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncViewport());
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_syncViewport);
    super.dispose();
  }

  void _syncViewport() {
    if (!mounted) return;
    if (!widget.scrollController.hasClients) {
      if (_startFraction != 0.0 || _endFraction != 1.0) {
        setState(() {
          _startFraction = 0.0;
          _endFraction = 1.0;
        });
      }
      return;
    }
    final pos = widget.scrollController.position;
    final totalWidth = pos.viewportDimension + pos.maxScrollExtent;
    if (totalWidth <= 0 || pos.maxScrollExtent <= 0) {
      if (_startFraction != 0.0 || _endFraction != 1.0) {
        setState(() {
          _startFraction = 0.0;
          _endFraction = 1.0;
        });
      }
      return;
    }

    final start = (pos.pixels / totalWidth).clamp(0.0, 1.0);
    final end =
        ((pos.pixels + pos.viewportDimension) / totalWidth).clamp(0.0, 1.0);

    if ((start - _startFraction).abs() > 0.005 ||
        (end - _endFraction).abs() > 0.005) {
      setState(() {
        _startFraction = start;
        _endFraction = end;
      });
    }
  }

  void _scrubToLocalX(double localX, double trackWidth) {
    if (!widget.scrollController.hasClients || trackWidth <= 0) return;
    final pos = widget.scrollController.position;
    if (pos.maxScrollExtent <= 0) return;

    final fraction = (localX / trackWidth).clamp(0.0, 1.0);
    final totalWidth = pos.viewportDimension + pos.maxScrollExtent;
    final targetOffset =
        (fraction * totalWidth - pos.viewportDimension / 2)
            .clamp(0.0, pos.maxScrollExtent);

    widget.scrollController.jumpTo(targetOffset);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.chests.isEmpty) return const SizedBox.shrink();

    final leftVal = widget.chests.first;
    final rightVal = widget.chests.last;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: PirateColors.cabinSurface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PirateColors.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _EdgeJumpChip(
                label: '← Sol ($leftVal)',
                color: PirateColors.emerald,
                onTap: widget.onJumpToLeft,
              ),
              Expanded(
                child: Text(
                  'Altın Mini-Haritası • ${widget.chests.length} sandık',
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: PirateColors.textSecondary,
                  ),
                ),
              ),
              _EdgeJumpChip(
                label: '($rightVal) Sağ →',
                color: PirateColors.goldBright,
                onTap: widget.onJumpToRight,
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final trackWidth = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) =>
                    _scrubToLocalX(details.localPosition.dx, trackWidth),
                onHorizontalDragUpdate: (details) =>
                    _scrubToLocalX(details.localPosition.dx, trackWidth),
                child: SizedBox(
                  height: 30,
                  width: trackWidth,
                  child: CustomPaint(
                    painter: _GoldMinimapPainter(
                      chests: widget.chests,
                      maxGold: math.max(1, widget.maxGold),
                      startFraction: _startFraction,
                      endFraction: _endFraction,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EdgeJumpChip extends StatelessWidget {
  const _EdgeJumpChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _GoldMinimapPainter extends CustomPainter {
  _GoldMinimapPainter({
    required this.chests,
    required this.maxGold,
    required this.startFraction,
    required this.endFraction,
  });

  final List<int> chests;
  final int maxGold;
  final double startFraction;
  final double endFraction;

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    canvas.drawRRect(
      bgRect,
      Paint()..color = PirateColors.oceanDeep.withValues(alpha: 0.85),
    );

    final n = chests.length;
    if (n == 0) return;

    const horizontalPad = 4.0;
    const verticalPad = 3.0;
    final usableWidth = math.max(1.0, size.width - horizontalPad * 2);
    final usableHeight = math.max(1.0, size.height - verticalPad * 2);
    final slotWidth = usableWidth / n;
    final barWidth = math.max(1.2, slotWidth * 0.72);

    for (var i = 0; i < n; i++) {
      final ratio = (chests[i] / maxGold).clamp(0.08, 1.0);
      final barHeight = math.max(3.0, ratio * usableHeight);
      final x = horizontalPad + i * slotWidth + (slotWidth - barWidth) / 2;
      final y = size.height - verticalPad - barHeight;

      final Color color;
      if (i == 0) {
        color = PirateColors.emerald;
      } else if (i == n - 1) {
        color = PirateColors.goldBright;
      } else {
        color = Color.lerp(
          PirateColors.brassMuted,
          PirateColors.goldWarm,
          ratio,
        )!;
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          const Radius.circular(1.5),
        ),
        Paint()..color = color,
      );
    }

    // Görünüm penceresi göstergesi (sadece dizi taşıyorsa belirgin çiz).
    if (startFraction > 0.001 || endFraction < 0.999) {
      final leftX = startFraction * size.width;
      final rightX = math.max(leftX + 12.0, endFraction * size.width);
      final clampedRight = math.min(size.width, rightX);
      final clampedLeft = math.max(0.0, clampedRight - (rightX - leftX));

      final windowRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(clampedLeft, 1, clampedRight, size.height - 1),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        windowRect,
        Paint()..color = PirateColors.compassBlue.withValues(alpha: 0.16),
      );
      canvas.drawRRect(
        windowRect,
        Paint()
          ..color = PirateColors.compassBlue.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GoldMinimapPainter oldDelegate) =>
      oldDelegate.chests != chests ||
      oldDelegate.maxGold != maxGold ||
      oldDelegate.startFraction != startFraction ||
      oldDelegate.endFraction != endFraction;
}
