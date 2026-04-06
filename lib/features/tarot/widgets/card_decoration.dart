import 'package:flutter/material.dart';

import '../../../app/theme.dart';

/// Outer radius of the main tarot card frame (must match [tarotCardDecoration]).
const double kTarotCardBorderRadius = 24;
const double kTarotCardBorderWidth = 1.2;

/// Radius for [ClipRRect] on card *content* only. Slightly smaller than
/// [kTarotCardBorderRadius] so clipping does not fight the stroked border at corners
/// (avoids missing/gapped corners when the same layer clips + draws border).
BorderRadius tarotCardInnerClipRadius() => BorderRadius.circular(
      kTarotCardBorderRadius - kTarotCardBorderWidth,
    );

BoxDecoration tarotCardDecoration() {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(kTarotCardBorderRadius),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppThemeConfig.cardTop, AppThemeConfig.cardBottom],
    ),
    border: Border.all(
      color: const Color(0xFF8E6246).withValues(alpha: 0.85),
      width: kTarotCardBorderWidth,
    ),
    boxShadow: const [
      BoxShadow(color: Colors.black38, blurRadius: 16, offset: Offset(0, 8)),
    ],
  );
}
