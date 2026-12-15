import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/pirate_theme.dart';
import 'chest_illustration.dart';

/// Sandık sırasındaki tek bir sandık kartı.
class ChestCard extends StatelessWidget {
  const ChestCard({
    super.key,
    required this.value,
    required this.isLeftEnd,
    required this.isRightEnd,
    this.isInteractive = true,
    this.badgeText,
    this.highlightColor,
    this.onTap,
  });

  final int value;
  final bool isLeftEnd;
  final bool isRightEnd;
  final bool isInteractive;
  final String? badgeText;
  final Color? highlightColor;
  final VoidCallback? onTap;

  bool get isPlayable => isLeftEnd || isRightEnd;

  @override
  Widget build(BuildContext context) {
    final Color activeColor = highlightColor ??
        (isLeftEnd && isRightEnd
            ? PirateColors.goldBright
            : isLeftEnd
                ? PirateColors.emerald
                : PirateColors.goldBright);

    final String? effectiveBadge = badgeText ??
        (isLeftEnd && isRightEnd
            ? 'SON'
            : isLeftEnd
                ? 'SOL'
                : isRightEnd
                    ? 'SAĞ'
                    : null);

    return SizedBox(
      width: 82,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isPlayable && isInteractive ? onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isPlayable
                    ? [
                        PirateColors.cabinElevated,
                        PirateColors.cabinSurface,
                      ]
                    : [
                        PirateColors.oceanMid.withValues(alpha: 0.72),
                        PirateColors.oceanDeep.withValues(alpha: 0.85),
                      ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isPlayable
                    ? activeColor.withValues(alpha: 0.9)
                    : PirateColors.borderSubtle.withValues(alpha: 0.55),
                width: isPlayable ? 2 : 1,
              ),
              boxShadow: isPlayable
                  ? [
                      BoxShadow(
                        color: activeColor.withValues(alpha: 0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxH = constraints.maxHeight;
                final compact = maxH.isFinite && maxH < 104;
                final iconSize = maxH.isFinite
                    ? math.max(24.0, math.min(40.0, maxH - 54.0))
                    : 40.0;
                final gap = compact ? 3.0 : 5.0;

                return FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (effectiveBadge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: activeColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: activeColor.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Text(
                            effectiveBadge,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: activeColor,
                            ),
                          ),
                        )
                      else
                        SizedBox(height: compact ? 14 : 17),
                      SizedBox(height: gap),
                      PirateChestIcon(
                        isPlayable: isPlayable,
                        accentColor: activeColor,
                        size: iconSize,
                      ),
                      SizedBox(height: gap),
                      Text(
                        '$value',
                        style: TextStyle(
                          fontSize: compact ? 16.5 : 18.5,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: isPlayable
                              ? PirateColors.textPrimary
                              : PirateColors.textSecondary.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
