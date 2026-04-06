import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../domain/tarot_card_data.dart';

List<String> _fortuneLuckyNumberSets(Random r) {
  final setCount = 3 + r.nextInt(2);
  return List<String>.generate(setCount, (_) {
    final values = List<int>.generate(3, (_) => 1 + r.nextInt(99));
    return values.map((v) => v.toString().padLeft(2, '0')).join(' - ');
  });
}

List<MapEntry<String, Color>> _fortuneLuckyColors(Random r) {
  final colorPool = <MapEntry<String, Color>>[
    const MapEntry('ชมพูพาสเทล', Color(0xFFFFB7D5)),
    const MapEntry('ฟ้าพาสเทล', Color(0xFFBDEBFF)),
    const MapEntry('ม่วงลาเวนเดอร์', Color(0xFFD7C4FF)),
    const MapEntry('เขียวมิ้นต์', Color(0xFFBFF4D6)),
    const MapEntry('เหลืองวานิลลา', Color(0xFFFFF2B2)),
    const MapEntry('พีชพาสเทล', Color(0xFFFFD1B3)),
    const MapEntry('ครีมนม', Color(0xFFFFF9EC)),
    const MapEntry('ฟ้าไลแลค', Color(0xFFC9D8FF)),
  ]..shuffle(r);
  final setCount = 3 + r.nextInt(2);
  return colorPool.take(setCount).toList();
}

Future<void> showTarotFortuneModal(BuildContext context, TarotCardData card) {
  final r = Random();
  final luckySets = _fortuneLuckyNumberSets(r);
  final luckyColors = _fortuneLuckyColors(r);
  final encounterChance = 1 + r.nextInt(100);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fortune',
    barrierColor: Colors.black12,
    transitionDuration: const Duration(milliseconds: 1),
    pageBuilder: (context, animation, secondaryAnimation) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(color: Colors.black45),
              ),
            ),
            Center(
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                tween: Tween<double>(begin: 0.95, end: 1),
                builder: (context, scale, child) {
                  final opacity = ((scale - 0.95) / 0.05).clamp(0.0, 1.0);
                  return Opacity(
                    opacity: opacity,
                    child: Transform.scale(scale: scale, child: child),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: GestureDetector(
                    onTap: () {},
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      if (card.isRare)
                        Text(
                          'โอกาสเจอ $encounterChance %',
                          style: const TextStyle(
                            color: Color(0xFFEFD0B7),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      if (card.isRare) const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF17131A),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF7A553D),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      card.name,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFFF5E7DB),
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      card.fortune,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFFD1C0B3),
                                        fontSize: 16,
                                        height: 1.4,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'เลขนำโชค',
                                        style: TextStyle(
                                          color: Color(0xFFE1B089),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: luckySets
                                            .map(
                                              (set) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF251C23),
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFF9E6C4A,
                                                    ),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Text(
                                                  set,
                                                  style: const TextStyle(
                                                    color: Color(0xFFEFD0B7),
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    decoration:
                                                        TextDecoration.none,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'สีนำโชค',
                                        style: TextStyle(
                                          color: Color(0xFFE1B089),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: luckyColors
                                            .map(
                                              (item) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF251C23),
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFF9E6C4A,
                                                    ),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      width: 10,
                                                      height: 10,
                                                      decoration: BoxDecoration(
                                                        color: item.value,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      item.key,
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xFFEFD0B7),
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        decoration:
                                                            TextDecoration.none,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: const Text('ปิด'),
                                    ),
                                  ],
                                ),
                              ),
                              if (card.isRare)
                                const Positioned.fill(
                                  child: IgnorePointer(
                                    child: _RareModalBorderSweep(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return child;
    },
  );
}

class _RareModalBorderSweep extends StatefulWidget {
  const _RareModalBorderSweep();

  @override
  State<_RareModalBorderSweep> createState() => _RareModalBorderSweepState();
}

class _RareModalBorderSweepState extends State<_RareModalBorderSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5600),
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
          painter: _RareModalBorderPainter(progress: _controller.value),
        );
      },
    );
  }
}

class _RareModalBorderPainter extends CustomPainter {
  const _RareModalBorderPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(1.6),
      const Radius.circular(20),
    );
    final sweep = SweepGradient(
      transform: GradientRotation(progress * 2 * pi),
      colors: const [
        Colors.transparent,
        Color(0x00FFD39E),
        Color(0x66FFD39E), // warm gold
        Color(0x99FF8BC2), // pink
        Color(0xAA9EC5FF), // soft blue
        Color(0x99C9A7FF), // lavender
        Color(0xCCFFE3B8), // bright highlight
        Color(0x77FFD39E),
        Color(0x22FF8BC2),
        Colors.transparent,
      ],
      stops: const [0.0, 0.12, 0.2, 0.28, 0.36, 0.44, 0.52, 0.62, 0.72, 1.0],
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..shader = sweep.createShader(rect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _RareModalBorderPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
