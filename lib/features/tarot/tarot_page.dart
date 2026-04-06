import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../domain/tarot_card_data.dart';
import '../history/tarot_history_page.dart';
import '../quota/fortune_quota_service.dart';
import '../quota/quota_appbar_indicator.dart';
import '../quota/quota_exhausted_modal.dart';
import '../topup/topup_page.dart';
import 'daily_tarot_page.dart';
import 'tarot_page_controller.dart';
import 'widgets/deck_fan_picker.dart';
import 'widgets/flip_tarot_card.dart';
import 'widgets/fortune_modal.dart';
import 'widgets/placeholder_card.dart';

const String kAppBackgroundAsset =
    'assets/background/5527c9e72db8ff8e13adc3bfe09c6b5b.jpg';

class TarotPage extends StatefulWidget {
  const TarotPage({super.key});

  @override
  State<TarotPage> createState() => _TarotPageState();
}

class _TarotPageState extends State<TarotPage> {
  late final TarotPageController _controller;
  int _selectionFxTick = 0;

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
          MaterialPageRoute<void>(builder: (context) => const TopUpPage()),
        );
        return false;
    }
  }

  Future<void> _onCardTapped() async {
    final card = _controller.selectedCard;
    if (card == null) {
      return;
    }
    // Prevent flipping to the front when quota is exhausted.
    if (!_controller.isFrontVisible) {
      final consumed = await FortuneQuotaService.consumeIfAvailable();
      if (consumed) {
        _controller.toggleCardFace();
        return;
      }
      final allowed = await _ensureQuotaForPreview();
      if (!allowed) {
        return;
      }
      await FortuneQuotaService.consumeIfAvailable();
    }
    _controller.toggleCardFace();
  }

  @override
  void initState() {
    super.initState();
    _controller = TarotPageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onOpenFortuneFromCard() async {
    final card = _controller.selectedCard;
    if (card == null || !_controller.isFrontVisible) {
      return;
    }
    await showTarotFortuneModal(context, card);
  }

  void _onCardPicked(TarotCardData card) {
    final changed = _controller.selectedCard?.name != card.name;
    _controller.drawCard(card);
    if (changed) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectionFxTick++;
      });
    }
  }

  Future<void> _onMenuSelected(String menuId) async {
    Navigator.of(context).pop();
    switch (menuId) {
      case 'new_reading':
        _controller.resetReading();
        break;
      case 'how_to':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ปัดซ้ายขวาเพื่อเลื่อนกองไพ่ แตะหรือปัดขึ้นเพื่อเลือกไพ่',
            ),
          ),
        );
        break;
      case 'recent':
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => const TarotHistoryPage(),
          ),
        );
        break;
      case 'daily':
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (context) => const DailyTarotPage()),
        );
        break;
      case 'about':
        showAboutDialog(
          context: context,
          applicationName: 'Numchok Tarot',
          applicationVersion: '1.0.0',
          children: const [
            Text('แอพสุ่มไพ่เพื่อความสนุกและฝึกอินเตอร์แอคชันแบบกองไพ่'),
          ],
        );
        break;
      case 'topup':
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (context) => const TopUpPage()),
        );
        break;
      case 'test_notify':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ปิดการทดสอบ noti ชั่วคราว')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final card = _controller.selectedCard;

        return Scaffold(
          appBar: AppBar(
            title: const Text('นำโชค v0.1'),
            centerTitle: true,
            backgroundColor: AppThemeConfig.appBarBg,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: const [QuotaAppBarIndicator()],
          ),
          drawer: Drawer(
            child: SafeArea(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const ListTile(
                    leading: Icon(Icons.auto_awesome),
                    title: Text('Numchok Tarot'),
                    subtitle: Text('เมนูหลัก'),
                  ),
                  const Divider(height: 0),
                  ListTile(
                    leading: const Icon(Icons.casino),
                    title: const Text('สุ่มใหม่'),
                    onTap: () => _onMenuSelected('new_reading'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notification_add_outlined),
                    title: const Text('ทดสอบแจ้งเตือน (5 วิ)'),
                    subtitle: const Text(
                      'Test notify — เหมาะกับตอนเทสเท่านั้น',
                      style: TextStyle(fontSize: 12),
                    ),
                    onTap: () => _onMenuSelected('test_notify'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: const Text('ประวัติการดู'),
                    onTap: () => _onMenuSelected('recent'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.today),
                    title: const Text('ไพ่ประจำวัน'),
                    onTap: () => _onMenuSelected('daily'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.payments_outlined),
                    title: const Text('เติมเงิน'),
                    onTap: () => _onMenuSelected('topup'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.touch_app),
                    title: const Text('วิธีเล่น'),
                    onTap: () => _onMenuSelected('how_to'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('เกี่ยวกับแอพ'),
                    onTap: () => _onMenuSelected('about'),
                  ),
                ],
              ),
            ),
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: Image.asset(
                  kAppBackgroundAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.high,
                ),
              ),
              Positioned.fill(
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.5)),
              ),
              Column(
                children: [
                  Expanded(
                    // One shared region: backdrop + scrollable card + deck pinned to the same bottom edge.
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          bottom: kDeckStripHeight,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(vertical: 8),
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
                                    child: card == null
                                        ? const SizedBox.shrink()
                                        : Container(
                                            key: ValueKey(
                                              'main-selected-name-${card.name}',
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
                                    child: card == null
                                        ? const PlaceholderCard()
                                        : TweenAnimationBuilder<double>(
                                            key: ValueKey(
                                              'main-card-switch-$_selectionFxTick',
                                            ),
                                            duration: const Duration(
                                              milliseconds: 360,
                                            ),
                                            tween: Tween<double>(
                                              begin: 14,
                                              end: 0,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            builder: (context, dy, child) {
                                              return Transform.translate(
                                                offset: Offset(0, dy),
                                                child: child,
                                              );
                                            },
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                FlipTarotCard(
                                                  card: card,
                                                  isFrontVisible: _controller
                                                      .isFrontVisible,
                                                  onTap: _onCardTapped,
                                                  onOpenFortune:
                                                      _onOpenFortuneFromCard,
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: kDeckStripHeight,
                          child: ClipRect(
                            child: DeckFanPicker(
                              deck: _controller.deck,
                              onCardPicked: _onCardPicked,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Disclaimer: แอพนี้ทำมาเพื่อความสนุกนะ :)',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
