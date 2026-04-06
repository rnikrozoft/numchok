import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../domain/tarot_card_data.dart';
import 'card_decoration.dart';

class FlipTarotCard extends StatelessWidget {
  const FlipTarotCard({
    super.key,
    required this.card,
    required this.isFrontVisible,
    required this.onTap,
    required this.onOpenFortune,
  });

  final TarotCardData card;
  final bool isFrontVisible;
  final VoidCallback onTap;
  final VoidCallback onOpenFortune;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(card.name),
        tween: Tween<double>(end: isFrontVisible ? 1 : 0),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
        builder: (context, value, child) {
          final angle = value * pi;
          final isShowingFront = value >= 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: isShowingFront
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _TarotCardFront(
                      card: card,
                      onOpenFortune: onOpenFortune,
                    ),
                  )
                : const _TarotCardBack(),
          );
        },
      ),
    );
  }
}

class _TarotCardBack extends StatelessWidget {
  const _TarotCardBack();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      decoration: tarotCardDecoration(),
      child: ClipRRect(
        borderRadius: tarotCardInnerClipRadius(),
        child: AspectRatio(
          aspectRatio: _TarotCardFront._faceAspect,
          child: const ColoredBox(
            color: AppThemeConfig.cardBottom,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Back side',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.4,
                        color: Color(0xFFF4EAE1),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tap to flip',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFC8B5A8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TarotCardFront extends StatelessWidget {
  const _TarotCardFront({required this.card, required this.onOpenFortune});

  final TarotCardData card;
  final VoidCallback onOpenFortune;

  static const double _cardWidth = 320;
  static const double _faceAspect = 1 / 1.29;

  @override
  Widget build(BuildContext context) {
    final asset = card.faceAsset;
    final content = asset != null
        ? Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: AppThemeConfig.cardBottom),
              Positioned.fill(
                child: Image.asset(
                  asset,
                  // cover = เต็มกรอบ widget ไม่มีแถบว่างด้านข้าง (contain จะเหลือพื้นหลังเมื่อสัดส่วนรูป ≠ กรอบ)
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.high,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                        Colors.black.withValues(alpha: 0.88),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 28, bottom: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          card.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Color(0xFFF4EAE1),
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(blurRadius: 8, color: Colors.black54),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'แตะอีกครั้งเพื่อกลับด้านหลัง',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFFE8D8CE),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: onOpenFortune,
                          child: const Text('ดูคำทำนาย'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )
        : Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(card.icon, size: 72, color: const Color(0xFFC78A62)),
                  const SizedBox(height: 16),
                  Text(
                    card.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      color: Color(0xFFF4EAE1),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'แตะอีกครั้งเพื่อกลับด้านหลัง',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFFC8B5A8),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: onOpenFortune,
                    child: const Text('ดูคำทำนาย'),
                  ),
                ],
              ),
            ),
          );

    return Stack(
      children: [
        Container(
          width: _cardWidth,
          decoration: tarotCardDecoration(),
          child: ClipRRect(
            borderRadius: tarotCardInnerClipRadius(),
            child: AspectRatio(
              aspectRatio: _faceAspect,
              child: content,
            ),
          ),
        ),
        if (card.isRare)
          const Positioned.fill(
            child: IgnorePointer(
              child: _RareBorderSweep(),
            ),
          ),
      ],
    );
  }
}

class _RareBorderSweep extends StatefulWidget {
  const _RareBorderSweep();

  @override
  State<_RareBorderSweep> createState() => _RareBorderSweepState();
}

class _RareBorderSweepState extends State<_RareBorderSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _RareBorderPainter(progress: _controller.value),
        );
      },
    );
  }
}

class _RareBorderPainter extends CustomPainter {
  const _RareBorderPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(1.8),
      const Radius.circular(kTarotCardBorderRadius),
    );
    final sweep = SweepGradient(
      transform: GradientRotation(progress * 2 * pi),
      colors: const [
        Colors.transparent,
        Color(0x00FFD39E),
        Color(0x88FFD39E),
        Color(0xFFFFE3B8),
        Color(0x55FFD39E),
        Color(0x00FFD39E),
        Colors.transparent,
      ],
      stops: const [0.0, 0.16, 0.26, 0.34, 0.42, 0.52, 1.0],
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..shader = sweep.createShader(rect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.1);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _RareBorderPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

