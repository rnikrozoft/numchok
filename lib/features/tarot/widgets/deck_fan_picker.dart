import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme.dart';
import '../../../domain/tarot_card_data.dart';
import 'mini_deck_card.dart';

class DeckFanPicker extends StatefulWidget {
  const DeckFanPicker({
    super.key,
    required this.deck,
    required this.onCardPicked,
  });

  final List<TarotCardData> deck;
  final ValueChanged<TarotCardData> onCardPicked;

  @override
  State<DeckFanPicker> createState() => _DeckFanPickerState();
}

class _DeckFanPickerState extends State<DeckFanPicker>
    with SingleTickerProviderStateMixin {
  static const int _visibleCardCount = 13;
  static const Duration _shuffleDuration = Duration(milliseconds: 120);

  /// Finger must move this far before the card is shown on the full-screen overlay.
  static const double _floatDragThreshold = 8.0;

  /// Higher = more deck travel per release velocity (max-inertia tuning).
  static const double _baseShuffleStep = 22.0;
  static const double _inertiaVelocityBoost = 1.18;

  final Random _random = Random();
  int? _activeCardIndex;
  Offset _dragOffset = Offset.zero;
  late final AnimationController _shuffleController;
  double _shuffleOffset = 0;
  bool _isShuffling = false;
  final int _deckStartOffset = 0;
  double _shuffleStartOffset = 0;
  double _shuffleStep = 0;
  bool _isTrackingHorizontalDrag = false;
  int? _hoverCardIndex;
  int? _verticalDragCardIndex;
  double _verticalDragDy = 0;
  int _lastHapticMs = 0;
  double _lastInertiaHapticOffset = 0;

  /// Smoothed px/s from recent horizontal drags — release velocity from the OS is often ~0 on lift-off.
  double _dragVelocityEstimate = 0;
  int? _lastDragUpdateMs;
  late List<int> _deckOrder;

  final GlobalKey _deckBoundsKey = GlobalKey();
  Rect? _deckRectGlobal;
  double _panelWidthForDrag = 430.0;
  OverlayEntry? _dragOverlayEntry;
  Offset? _dragGlobal;
  double? _floatingRotation;

  bool get _isDraggingCard => _activeCardIndex != null;

  bool _isFloatingCardActive(int index) =>
      _activeCardIndex == index && _dragOffset.distance > _floatDragThreshold;

  void _stopShuffleMotion() {
    if (_shuffleController.isAnimating) {
      _shuffleController.stop();
    }
    if (_isShuffling) {
      setState(() {
        _isShuffling = false;
      });
    }
  }

  /// Arc parameter 0..1 — full fan only; reflow/stacking happens on release (see [_endLongPress]).
  double _displayArcT(int visualIndex) {
    final slot = _circularSlotFor(visualIndex);
    return slot / (_visibleCardCount - 1);
  }

  double _rotationForVisualIndex(int visualIndex, double panelWidth) {
    final t = _displayArcT(visualIndex);
    const arcStart = -2.72;
    const arcEnd = -0.42;
    final arcAngle = arcStart + ((arcEnd - arcStart) * t);
    return (arcAngle + (pi / 2)) * 0.34;
  }

  void _scheduleDeckRectUpdate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final ctx = _deckBoundsKey.currentContext;
      final box = ctx?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final topLeft = box.localToGlobal(Offset.zero);
        setState(() {
          _deckRectGlobal = topLeft & box.size;
        });
      }
    });
  }

  void _removeDragOverlay() {
    _dragOverlayEntry?.remove();
    _dragOverlayEntry = null;
  }

  void _ensureDragOverlay() {
    if (!mounted || _dragOverlayEntry != null || _dragGlobal == null) {
      return;
    }
    _dragOverlayEntry = OverlayEntry(
      builder: (ctx) => _buildDragOverlayLayer(ctx),
    );
    Overlay.of(context).insert(_dragOverlayEntry!);
  }

  Widget _buildDragOverlayLayer(BuildContext overlayContext) {
    const cardWidth = 112.0;
    const cardHeight = 168.0;
    final g = _dragGlobal;
    final idx = _activeCardIndex;
    if (g == null || idx == null) {
      return const SizedBox.shrink();
    }
    final rot =
        _floatingRotation ?? _rotationForVisualIndex(idx, _panelWidthForDrag);
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: true,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: g.dx - cardWidth / 2,
                top: g.dy - cardHeight / 2,
                child: Transform.rotate(
                  angle: rot,
                  child: MiniDeckCard(
                    width: cardWidth,
                    height: cardHeight,
                    highlighted: true,
                    selectedEnough: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _deckOrder = List<int>.generate(widget.deck.length, (i) => i);
    _shuffleController =
        AnimationController(vsync: this, duration: _shuffleDuration)
          ..addListener(() {
            final curved = Curves.easeOutCubic.transform(
              _shuffleController.value,
            );
            setState(() {
              _shuffleOffset = _shuffleStartOffset + (curved * _shuffleStep);
            });
            _emitInertiaHapticIfNeeded();
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              setState(() {
                _isShuffling = false;
              });
            }
          });
  }

  @override
  void dispose() {
    _removeDragOverlay();
    _shuffleController.dispose();
    super.dispose();
  }

  void _startLongPress(int index) {
    _stopShuffleMotion();
    _removeDragOverlay();
    setState(() {
      _activeCardIndex = index;
      _dragOffset = Offset.zero;
      _hoverCardIndex = index;
      _dragGlobal = null;
      _floatingRotation = null;
    });
    _scheduleDeckRectUpdate();
  }

  void _updateLongPress(int index, LongPressMoveUpdateDetails details) {
    if (_activeCardIndex == null || _activeCardIndex != index) {
      return;
    }
    setState(() {
      _dragOffset = details.offsetFromOrigin;
      _dragGlobal = details.globalPosition;
      if (_dragOffset.distance > _floatDragThreshold &&
          _floatingRotation == null) {
        _floatingRotation = _rotationForVisualIndex(index, _panelWidthForDrag);
      }
    });
    if (_dragOffset.distance > _floatDragThreshold) {
      _ensureDragOverlay();
    }
    _dragOverlayEntry?.markNeedsBuild();
  }

  void _finishLongPress() {
    _removeDragOverlay();
    setState(() {
      _activeCardIndex = null;
      _dragOffset = Offset.zero;
      _hoverCardIndex = null;
      _dragGlobal = null;
      _floatingRotation = null;
    });
  }

  int _normalizeDeckIndex(int rawIndex) {
    final len = widget.deck.length;
    return ((rawIndex % len) + len) % len;
  }

  double _circularSlotFor(int visualIndex) {
    final span = _visibleCardCount.toDouble();
    final shifted = visualIndex + _shuffleOffset;
    final wrapped = shifted - (shifted / span).floor() * span;
    return wrapped;
  }

  void _pickCardAtVisualIndex(int visualIndex) {
    _stopShuffleMotion();
    final slot = _circularSlotFor(visualIndex).round();
    final orderedIndex = _normalizeDeckIndex(_deckStartOffset + slot);
    final cardId = _deckOrder[orderedIndex];
    final selected = widget.deck[cardId];
    final targetIndex = _random.nextInt(_deckOrder.length);

    setState(() {
      _isShuffling = false;
      _isTrackingHorizontalDrag = false;
      _hoverCardIndex = null;
      _deckOrder.removeAt(orderedIndex);
      _deckOrder.insert(targetIndex, cardId);
    });

    widget.onCardPicked(selected);
  }

  /// Return card to the deck and insert at a random index (discard / swipe sideways or down).
  void _discardCardToDeckWithReorder(int visualIndex) {
    _stopShuffleMotion();
    final slot = _circularSlotFor(visualIndex).round();
    final orderedIndex = _normalizeDeckIndex(_deckStartOffset + slot);
    final cardId = _deckOrder[orderedIndex];
    final newIndex = _random.nextInt(_deckOrder.length);
    setState(() {
      _isTrackingHorizontalDrag = false;
      _hoverCardIndex = null;
      _deckOrder.removeAt(orderedIndex);
      _deckOrder.insert(newIndex, cardId);
    });
  }

  Future<void> _playShuffleAnimation({
    required double directionHint,
    VoidCallback? onCompleted,
  }) async {
    final wasAnimating = _shuffleController.isAnimating;
    if (wasAnimating) {
      _shuffleController.stop();
    }
    final direction = directionHint >= 0 ? 1.0 : -1.0;
    final velocity = directionHint.abs();
    // Strong inertia: large travel + long coast time that grows with flick speed.
    final velocityFactor = (velocity / 210).clamp(5.0, 72.0);
    final coastMs = (260 + velocity * 0.52).round().clamp(260, 2200);
    _shuffleController.duration = Duration(milliseconds: coastMs);
    final additionalStep = direction * _baseShuffleStep * velocityFactor;
    setState(() {
      _isShuffling = true;
      _shuffleStartOffset = _shuffleOffset;
      _shuffleStep = wasAnimating
          ? (_shuffleStep * 0.9) + additionalStep
          : additionalStep;
    });
    _lastInertiaHapticOffset = _shuffleOffset;
    await _shuffleController.forward(from: 0);
    if (!mounted) {
      return;
    }
    onCompleted?.call();
  }

  void _endLongPress(LongPressEndDetails details) {
    final idx = _activeCardIndex;
    if (idx == null) {
      return;
    }
    final o = _dragOffset;
    final v = details.velocity.pixelsPerSecond;
    final global = _dragGlobal ?? details.globalPosition;
    final outsideDeck =
        _deckRectGlobal != null && !_deckRectGlobal!.contains(global);

    if (o.distance < 22 && v.distance < 180) {
      if (outsideDeck) {
        _finishLongPress();
        _discardCardToDeckWithReorder(idx);
      } else {
        _finishLongPress();
      }
      return;
    }

    final isUpDominant = o.dy < -28 && (-o.dy) >= o.dx.abs();
    final isSideDominant = o.dx.abs() > o.dy.abs() && o.dx.abs() > 28;
    final isDownDominant = o.dy > 28 && o.dy >= o.dx.abs();

    final flickUp = v.dy < -200 && v.dy.abs() >= v.dx.abs();
    final flickSide = v.dx.abs() > 240 && v.dx.abs() >= v.dy.abs();
    final flickDown = v.dy > 200 && v.dy >= v.dx.abs();

    if ((isUpDominant || flickUp) && !isSideDominant && !isDownDominant) {
      _finishLongPress();
      _pickCardAtVisualIndex(idx);
      return;
    }
    if (isSideDominant || isDownDominant || flickSide || flickDown) {
      _finishLongPress();
      _discardCardToDeckWithReorder(idx);
      return;
    }
    if (outsideDeck) {
      _finishLongPress();
      _discardCardToDeckWithReorder(idx);
      return;
    }
    _finishLongPress();
  }

  double _effectiveReleaseVelocityX(DragEndDetails details) {
    final reported = details.velocity.pixelsPerSecond.dx;
    final estimated = _dragVelocityEstimate;
    // Prefer whichever reflects the finger motion better (reported is often weak at lift-off).
    return reported.abs() >= estimated.abs() ? reported : estimated;
  }

  void _onQuickFlick(DragEndDetails details) {
    _isTrackingHorizontalDrag = false;
    _lastDragUpdateMs = null;
    if (_isDraggingCard) {
      return;
    }
    final velocityX = _effectiveReleaseVelocityX(details);
    _dragVelocityEstimate = 0;
    if (velocityX.abs() < 48) {
      return;
    }
    if (velocityX.abs() > 1400) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    _playShuffleAnimation(directionHint: velocityX * _inertiaVelocityBoost);
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    if (_isDraggingCard) {
      return;
    }
    _stopShuffleMotion();
    _isTrackingHorizontalDrag = true;
    _lastDragUpdateMs = null;
    _dragVelocityEstimate = 0;
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (!_isTrackingHorizontalDrag || _isDraggingCard) {
      return;
    }
    setState(() {
      _shuffleOffset += details.delta.dx / 16;
    });
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (_lastDragUpdateMs != null) {
      final dtSec = max(1, nowMs - _lastDragUpdateMs!) / 1000.0;
      final instant = details.delta.dx / dtSec;
      _dragVelocityEstimate = _dragVelocityEstimate * 0.76 + instant * 0.24;
    }
    _lastDragUpdateMs = nowMs;
    if (nowMs - _lastHapticMs > 22 && details.delta.dx.abs() > 0.4) {
      _lastHapticMs = nowMs;
      HapticFeedback.mediumImpact();
    }
  }

  void _emitInertiaHapticIfNeeded() {
    if (!_shuffleController.isAnimating || _isTrackingHorizontalDrag) {
      return;
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final offsetDelta = (_shuffleOffset - _lastInertiaHapticOffset).abs();
    if (nowMs - _lastHapticMs > 28 && offsetDelta > 0.04) {
      _lastHapticMs = nowMs;
      _lastInertiaHapticOffset = _shuffleOffset;
      HapticFeedback.selectionClick();
    }
  }

  void _selectCardAtIndex(int index) {
    if (_isDraggingCard) {
      return;
    }
    _pickCardAtVisualIndex(index);
  }

  void _onVerticalDragStart(int index) {
    if (_isDraggingCard) {
      return;
    }
    _stopShuffleMotion();
    _verticalDragCardIndex = index;
    _verticalDragDy = 0;
  }

  void _onVerticalDragUpdate(int index, DragUpdateDetails details) {
    if (_isDraggingCard || _verticalDragCardIndex != index) {
      return;
    }
    _verticalDragDy += details.delta.dy;
    if (_verticalDragDy <= -42) {
      _verticalDragCardIndex = null;
      _verticalDragDy = 0;
      _selectCardAtIndex(index);
    }
  }

  void _onVerticalDragEnd(int index, DragEndDetails details) {
    if (_isDraggingCard || _verticalDragCardIndex != index) {
      _verticalDragCardIndex = null;
      _verticalDragDy = 0;
      return;
    }
    final velocityY = details.velocity.pixelsPerSecond.dy;
    final draggedUpEnough = _verticalDragDy <= -30;
    final flickedUp = velocityY < -240;
    _verticalDragCardIndex = null;
    _verticalDragDy = 0;
    if (draggedUpEnough || flickedUp) {
      _selectCardAtIndex(index);
    }
  }

  double _easeOutSigned(double value, double limit) {
    final magnitude = value.abs();
    final eased = limit * (1 - exp(-magnitude / limit));
    return value >= 0 ? eased : -eased;
  }

  @override
  Widget build(BuildContext context) {
    const cardWidth = 112.0;
    const cardHeight = 168.0;

    return SizedBox(
      key: const ValueKey('deck-picker'),
      height: kDeckStripHeight,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, outerConstraints) {
          final panelWidth = min(outerConstraints.maxWidth, 430.0);
          _panelWidthForDrag = panelWidth;
          // Arc center was ~19px below strip bottom at the old 395px height; keep that offset.
          final circleCenterY = kDeckStripHeight + 19.0;
          final drawOrder = List<int>.generate(_visibleCardCount, (i) => i)
            ..sort((a, b) {
              final sa = _circularSlotFor(a);
              final sb = _circularSlotFor(b);
              return sa.compareTo(sb);
            });
          final statusText = _isShuffling
              ? 'กำลังสุ่มไพ่ใหม่...'
              : _isDraggingCard
              ? 'ลากไพ่ได้ทั้งจอ · ปล่อยนอกกอง=สุ่มกลับกอง · ขึ้น=เลือก · ซ้าย/ขวา/ลง=ทิ้ง'
              : 'เลื่อนไพ่ไปทางซ้าย-ขวาเพื่อสุ่ม';

          return Center(
            child: SizedBox(
              key: _deckBoundsKey,
              width: panelWidth,
              height: kDeckStripHeight,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  ...drawOrder.map((index) {
                    final t = _displayArcT(index);
                    const arcStart = -2.72;
                    const arcEnd = -0.42;
                    const circleRadius = 282.0;
                    final circleCenterX = panelWidth / 2;
                    final arcAngle = arcStart + ((arcEnd - arcStart) * t);
                    final x = circleCenterX + cos(arcAngle) * circleRadius;
                    final y = circleCenterY + sin(arcAngle) * circleRadius;
                    final angle = (arcAngle + (pi / 2)) * 0.34;
                    final isActive = _activeCardIndex == index;
                    final isHovered = _hoverCardIndex == index;
                    final floating = _isFloatingCardActive(index);
                    final pullDyRaw = isActive && !floating
                        ? _dragOffset.dy
                        : 0.0;
                    final pullDxRaw = isActive && !floating
                        ? _dragOffset.dx
                        : 0.0;
                    final pullDy = isActive && !floating
                        ? _easeOutSigned(pullDyRaw, 120)
                        : 0.0;
                    final pullDx = isActive && !floating
                        ? _easeOutSigned(pullDxRaw, 120)
                        : 0.0;
                    final selectedEnough =
                        isActive &&
                        !floating &&
                        (max(0.0, -_dragOffset.dy) +
                                (_dragOffset.dx.abs() * 0.25) >
                            82);

                    return Positioned(
                      key: ValueKey('deck-card-$index'),
                      left: x - (cardWidth / 2) + pullDx,
                      top: y + pullDy,
                      child: Transform.rotate(
                        angle: angle,
                        child: Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: (_) => _stopShuffleMotion(),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (_) {
                              _stopShuffleMotion();
                              setState(() {
                                _hoverCardIndex = index;
                              });
                            },
                            onTapUp: (_) {
                              if (!_isDraggingCard) {
                                setState(() {
                                  _hoverCardIndex = null;
                                });
                              }
                            },
                            onTapCancel: () {
                              if (!_isDraggingCard) {
                                setState(() {
                                  _hoverCardIndex = null;
                                });
                              }
                            },
                            onTap: () => _selectCardAtIndex(index),
                            onHorizontalDragStart: _onHorizontalDragStart,
                            onHorizontalDragUpdate: _onHorizontalDragUpdate,
                            onHorizontalDragEnd: _onQuickFlick,
                            onVerticalDragStart: (_) =>
                                _onVerticalDragStart(index),
                            onVerticalDragUpdate: (details) =>
                                _onVerticalDragUpdate(index, details),
                            onVerticalDragEnd: (details) =>
                                _onVerticalDragEnd(index, details),
                            onLongPressStart: (_) => _startLongPress(index),
                            onLongPressMoveUpdate: (details) =>
                                _updateLongPress(index, details),
                            onLongPressEnd: _endLongPress,
                            child: Opacity(
                              opacity: floating ? 0 : 1,
                              child: MiniDeckCard(
                                width: cardWidth,
                                height: cardHeight,
                                highlighted: isActive || isHovered,
                                selectedEnough: selectedEnough,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 28,
                    child: Text(
                      statusText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color.fromARGB(255, 255, 255, 255),
                        fontSize: 28,
                        fontFamily: 'serif',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
