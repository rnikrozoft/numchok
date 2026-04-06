import 'package:flutter/material.dart';

const String kMiniCardBackAsset =
    'assets/background/5182c9ebb89c2fbd74b7da4f32cc3584.jpg';

class MiniDeckCard extends StatelessWidget {
  const MiniDeckCard({
    super.key,
    required this.width,
    required this.height,
    required this.highlighted,
    required this.selectedEnough,
  });

  final double width;
  final double height;
  final bool highlighted;
  final bool selectedEnough;

  @override
  Widget build(BuildContext context) {
    final accent = selectedEnough
        ? const Color(0xFFE6B28A)
        : (highlighted
            ? const Color(0xFFC78A62)
            : const Color(0xFF9A6B4A));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.transparent,
        border: Border.all(color: accent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: selectedEnough
                ? const Color(0xFFE6B28A).withValues(alpha: 0.33)
                : (highlighted
                    ? const Color(0xFFC78A62).withValues(alpha: 0.30)
                    : Colors.black26),
            blurRadius: selectedEnough ? 16 : (highlighted ? 12 : 7),
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: const Color(0xFF0D0C10),
          child: Image.asset(
            kMiniCardBackAsset,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
