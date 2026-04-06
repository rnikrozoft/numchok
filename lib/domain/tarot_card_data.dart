import 'package:flutter/material.dart';

class TarotCardData {
  const TarotCardData({
    required this.name,
    required this.icon,
    required this.fortune,
    this.faceAsset,
    bool isRare = false,
  }) : _isRare = isRare;

  final String name;
  final IconData icon;
  final String fortune;

  /// When set, the large flipped front shows this image instead of icon + text.
  final String? faceAsset;

  /// Keep nullable backing field to survive hot-reload shape changes safely.
  /// Some stale instances can temporarily carry `null` at runtime.
  final bool? _isRare;

  /// Rare cards get a flowing glow effect around the main card border.
  bool get isRare => _isRare ?? false;
}
