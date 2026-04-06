import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../domain/tarot_card_data.dart';
import '../quota/fortune_quota_service.dart';
import '../quota/quota_appbar_indicator.dart';
import '../quota/quota_exhausted_modal.dart';
import '../topup/topup_page.dart';
import 'data/tarot_deck.dart';
import 'widgets/flip_tarot_card.dart';
import 'widgets/fortune_modal.dart';
import 'widgets/mini_deck_card.dart';

const String kDailyPageBackgroundAsset =
    'assets/background/5527c9e72db8ff8e13adc3bfe09c6b5b.jpg';

class DailyTarotPage extends StatefulWidget {
  const DailyTarotPage({super.key});

  @override
  State<DailyTarotPage> createState() => _DailyTarotPageState();
}

class _DailyTarotPageState extends State<DailyTarotPage> {
  late final List<TarotCardData> _cards;
  TarotCardData? _selectedCard;
  bool _isFrontVisible = false;

  Future<bool> _ensureQuotaForPreview() async {
    final status = await FortuneQuotaService.getStatus();
    if (status.hasQuota) {
      return true;
    }
    if (!mounted) {
      return false;
    }
    final action = await showQuotaExhaustedModal(
      context,
      cooldownRemaining: status.cooldownRemaining,
    );
    if (!mounted || action == null) {
      return false;
    }
    switch (action) {
      case QuotaExhaustedAction.watchAd:
        await FortuneQuotaService.resetQuotaNow();
        if (!mounted) {
          return false;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('รีเซ็ตโควต้าแล้ว (โหมดชั่วคราว)')),
        );
        return true;
      case QuotaExhaustedAction.topUp:
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => const TopUpPage(),
          ),
        );
        return false;
    }
  }

  List<TarotCardData> _dailyCards() {
    final now = DateTime.now();
    final seed = (now.year * 10000) + (now.month * 100) + now.day;
    final deck = List<TarotCardData>.from(tarotDeck)..shuffle(Random(seed));
    return deck.take(3).toList();
  }

  @override
  void initState() {
    super.initState();
    _cards = _dailyCards();
    _selectedCard = _cards.isNotEmpty ? _cards.first : null;
  }

  void _selectCard(TarotCardData card) {
    setState(() {
      _selectedCard = card;
      _isFrontVisible = false;
    });
  }

  Future<void> _toggleCardFace() async {
    if (_selectedCard == null) {
      return;
    }
    // Prevent flipping to the front when quota is exhausted.
    if (!_isFrontVisible) {
      final consumed = await FortuneQuotaService.consumeIfAvailable();
      if (consumed) {
        setState(() {
          _isFrontVisible = !_isFrontVisible;
        });
        return;
      }
      final allowed = await _ensureQuotaForPreview();
      if (!allowed) {
        return;
      }
      await FortuneQuotaService.consumeIfAvailable();
    }
    setState(() {
      _isFrontVisible = !_isFrontVisible;
    });
  }

  Future<void> _openFortune() async {
    final card = _selectedCard;
    if (card == null || !_isFrontVisible) {
      return;
    }
    await showTarotFortuneModal(context, card);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeConfig.scaffoldBg,
      appBar: AppBar(
        title: const Text('ไพ่ประจำวัน'),
        centerTitle: true,
        backgroundColor: AppThemeConfig.appBarBg,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: const [QuotaAppBarIndicator()],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              kDailyPageBackgroundAsset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              filterQuality: FilterQuality.high,
            ),
          ),
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.5),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 16,
                      bottom: kDeckStripHeight,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, -0.08),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: _selectedCard == null
                                  ? const Padding(
                                      key: ValueKey('daily-empty-label'),
                                      padding: EdgeInsets.symmetric(horizontal: 24),
                                      child: Text(
                                        'ไพ่ประจำวัน 3 ใบ\nแตะไพ่ด้านล่างเพื่อเริ่มดูคำทำนาย',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          height: 1.35,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      key: ValueKey(
                                        'daily-selected-name-${_selectedCard!.name}',
                                      ),
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                    ),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.97,
                                      end: 1,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: _selectedCard == null
                                  ? const SizedBox.shrink()
                                  : FlipTarotCard(
                                      key: ValueKey(_selectedCard!.name),
                                      card: _selectedCard!,
                                      isFrontVisible: _isFrontVisible,
                                      onTap: _toggleCardFace,
                                      onOpenFortune: _openFortune,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: kDeckStripHeight,
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List<Widget>.generate(_cards.length, (
                            index,
                          ) {
                            final card = _cards[index];
                            final isSelected = _selectedCard?.name == card.name;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: _DailyDeckCard(
                                card: card,
                                order: index + 1,
                                highlighted: isSelected,
                                onTap: () => _selectCard(card),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyDeckCard extends StatelessWidget {
  const _DailyDeckCard({
    required this.card,
    required this.order,
    required this.highlighted,
    required this.onTap,
  });

  final TarotCardData card;
  final int order;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 96,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MiniDeckCard(
              width: 96,
              height: 142,
              highlighted: highlighted,
              selectedEnough: card.isRare,
            ),
            const SizedBox(height: 8),
            Text(
              'ใบที่ $order',
              style: const TextStyle(
                color: Color(0xFFEFD0B7),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
