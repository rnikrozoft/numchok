import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NumchokApp());
}

class AppAssets {
  static const String backgroundWallpaper = 'assets/background/bd.jpg';
  static const String sampleCardFace = 'assets/cards/sample_front_01.jpg';
}

/// Height of the bottom deck strip. Smaller leaves more vertical space for the main card.
const double kDeckStripHeight = 300.0;

class AppThemeConfig {
  static const Color seedColor = Color(0xFFC78A62);
  static const Color scaffoldBg = Color(0xFF0B0A0D);
  static const Color appBarBg = Color(0xCC121116);
  static const Color primaryText = Color(0xFFF4EAE1);
  static const Color secondaryText = Color(0xFFC8B5A8);
  static const Color cardTop = Color(0xFF1A151B);
  static const Color cardBottom = Color(0xFF0E0C11);

  static ThemeData theme() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: scaffoldBg,
      useMaterial3: true,
    );
    return ThemeData(
      colorScheme: base.colorScheme,
      scaffoldBackgroundColor: base.scaffoldBackgroundColor,
      useMaterial3: base.useMaterial3,
      textTheme: GoogleFonts.notoSansThaiTextTheme(base.textTheme),
      primaryTextTheme: GoogleFonts.notoSansThaiTextTheme(
        base.primaryTextTheme,
      ),
    );
  }
}

class NumchokApp extends StatelessWidget {
  const NumchokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Numchok Tarot',
      theme: AppThemeConfig.theme(),
      home: const TarotPage(),
    );
  }
}

class TarotCardData {
  const TarotCardData({
    required this.name,
    required this.icon,
    required this.fortune,
    this.faceAsset,
  });

  final String name;
  final IconData icon;
  final String fortune;

  /// When set, the large flipped front shows this image instead of icon + text.
  final String? faceAsset;
}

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
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fortune',
    barrierColor: Colors.black12,
    transitionDuration: const Duration(milliseconds: 250),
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
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF17131A),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF7A553D)),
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF251C23),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFF9E6C4A),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    set,
                                    style: const TextStyle(
                                      color: Color(0xFFEFD0B7),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.none,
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF251C23),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFF9E6C4A),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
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
                                          color: Color(0xFFEFD0B7),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.none,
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
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('ปิด'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class TarotPage extends StatefulWidget {
  const TarotPage({super.key});

  @override
  State<TarotPage> createState() => _TarotPageState();
}

class _TarotPageState extends State<TarotPage> {
  final List<TarotCardData> _deck = const [
    TarotCardData(
      name: 'The Magician',
      icon: Icons.auto_awesome,
      fortune:
          'พลังสร้างสรรค์พร้อมลงมือ — วันนี้ความตั้งใจจะจับของเป็นรูปเป็นร่างได้ง่ายขึ้น',
      // faceAsset: 'assets/cards/the-magician.jpg',
    ),
    TarotCardData(
      name: 'The Sleep Priestess',
      icon: Icons.bedtime,
      fortune: 'จักรวาลบอกให้พัก 15 นาที แล้วปัญหายากๆ จะง่ายขึ้นแบบงงๆ',
    ),
    TarotCardData(
      name: 'Wheel of Wi-Fi',
      icon: Icons.wifi,
      fortune: 'อินเทอร์เน็ตจะใจดี งานไหลลื่น แต่ระวังเผลอไถฟีดเกินเวลา',
    ),
    TarotCardData(
      name: 'The Cat of Destiny',
      icon: Icons.pets,
      fortune: 'จะเจอความน่ารักฮีลใจ และมีคนอยากชวนคุยเรื่องแมว',
    ),
    TarotCardData(
      name: 'The Snack Tower',
      icon: Icons.cookie,
      fortune: 'พลังงานเพิ่มทันทีเมื่อมีของกิน ระวังสั่งขนมเกินความจำเป็น',
    ),
    TarotCardData(
      name: 'The Keyboard Knight',
      icon: Icons.keyboard,
      fortune: 'งานที่ค้างจะเสร็จไวแบบคอมโบติด ขอแค่เริ่มพิมพ์บรรทัดแรก',
    ),
    TarotCardData(
      name: 'The Chill Sun',
      icon: Icons.wb_sunny,
      fortune: 'เป็นวันที่เหมาะกับการยิ้มให้ตัวเอง เรื่องเล็กๆ จะกลายเป็นโชคดี',
    ),
    TarotCardData(
      name: 'The Lucky Umbrella',
      icon: Icons.umbrella,
      fortune: 'ฝนที่ดูเหมือนอุปสรรคจะพาไปเจอโอกาสใหม่แบบไม่คาดคิด',
    ),
    TarotCardData(
      name: 'The Coffee Comet',
      icon: Icons.coffee,
      fortune: 'คาเฟอีนแก้วนี้จะพาไอเดียพุ่งแรง งานที่ตันจะเริ่มไหล',
    ),
    TarotCardData(
      name: 'The Quiet Compass',
      icon: Icons.explore,
      fortune: 'เลือกทางที่ใจสงบที่สุด แล้วผลลัพธ์จะดีเกินกว่าที่คาด',
    ),
    TarotCardData(
      name: 'The Bubble Shield',
      icon: Icons.shield_moon,
      fortune: 'วันนี้พลังป้องกันดีมาก เรื่องจุกจิกจะผ่านไปแบบเบาๆ',
    ),
    TarotCardData(
      name: 'The Moon Playlist',
      icon: Icons.music_note,
      fortune: 'เพลงที่เปิดจะพอดีกับอารมณ์ และช่วยฮีลใจอย่างไม่น่าเชื่อ',
    ),
    TarotCardData(
      name: 'The Paper Crane',
      icon: Icons.send,
      fortune: 'ข้อความเล็กๆ ที่ส่งไปวันนี้อาจกลายเป็นจุดเริ่มต้นที่ดี',
    ),
    TarotCardData(
      name: 'The Pixel Lantern',
      icon: Icons.light_mode,
      fortune: 'สิ่งที่สับสนจะชัดขึ้นเมื่อคุณยอมช้าลงอีกนิด',
    ),
    TarotCardData(
      name: 'The Mango Star',
      icon: Icons.local_florist,
      fortune: 'มีเกณฑ์ได้ของอร่อยฟรี หรือมีคนแชร์ของโปรดให้',
    ),
    TarotCardData(
      name: 'The Calm Thunder',
      icon: Icons.thunderstorm,
      fortune: 'งานด่วนจะมาเร็ว แต่คุณจะจัดการได้นิ่งกว่าทุกครั้ง',
    ),
    TarotCardData(
      name: 'The Silver Key',
      icon: Icons.key,
      fortune: 'คำตอบที่หาอยู่จะโผล่มาในจังหวะที่ไม่คาดคิด',
    ),
    TarotCardData(
      name: 'The Blue Bicycle',
      icon: Icons.pedal_bike,
      fortune: 'การขยับตัวเล็กๆ วันนี้จะทำให้พลังงานโดยรวมดีขึ้นมาก',
    ),
    TarotCardData(
      name: 'The Tiny Dragon',
      icon: Icons.whatshot,
      fortune: 'ความกล้าก้อนเล็กจะจุดไฟให้โปรเจกต์ใหญ่เดินต่อได้',
    ),
    TarotCardData(
      name: 'The Stardust Letter',
      icon: Icons.mark_email_read,
      fortune: 'จะได้รับข่าวที่รอมานาน หรือได้คำตอบที่ทำให้โล่งใจ',
    ),
    TarotCardData(
      name: 'The Honey Clock',
      icon: Icons.schedule,
      fortune: 'จังหวะเวลาวันนี้ดีมาก นัดหมายและแผนจะลงตัวเป็นพิเศษ',
    ),
    TarotCardData(
      name: 'The Neon Bridge',
      icon: Icons.compare_arrows,
      fortune: 'ความสัมพันธ์หรือดีลสำคัญจะเชื่อมกันได้อย่างราบรื่น',
    ),
    TarotCardData(
      name: 'The Wind Notebook',
      icon: Icons.menu_book,
      fortune: 'ไอเดียที่จดวันนี้จะกลายเป็นของจริงในไม่ช้า',
    ),
    TarotCardData(
      name: 'The Comfy Hoodie',
      icon: Icons.checkroom,
      fortune: 'เลือกความสบายก่อน แล้วประสิทธิภาพจะดีขึ้นแบบแปลกใจ',
    ),
    TarotCardData(
      name: 'The Golden Earbuds',
      icon: Icons.headphones,
      fortune: 'ได้ยินคำแนะนำดีๆ จากคนรอบตัว ลองเปิดใจฟังดู',
    ),
    TarotCardData(
      name: 'The Spiral Shell',
      icon: Icons.waves,
      fortune: 'กลับไปทบทวนพื้นฐานอีกครั้ง แล้วทุกอย่างจะเรียงตัวใหม่',
    ),
    TarotCardData(
      name: 'The Lantern Cat',
      icon: Icons.nightlight,
      fortune: 'ค่ำคืนนี้เหมาะกับการพักใจ แล้วคำตอบจะโผล่มาเอง',
    ),
    TarotCardData(
      name: 'The Glacier Mint',
      icon: Icons.ac_unit,
      fortune: 'ใจเย็นเข้าไว้ แล้วสถานการณ์ร้อนๆ จะคลี่คลายอย่างนุ่มนวล',
    ),
    TarotCardData(
      name: 'The Rocket Pen',
      icon: Icons.edit_note,
      fortune: 'สิ่งที่เขียนหรือพรีเซนต์วันนี้มีแววโดดเด่นเกินคาด',
    ),
    TarotCardData(
      name: 'The Cherry Portal',
      icon: Icons.open_in_new,
      fortune: 'ประตูบานใหม่กำลังเปิด ลองรับโอกาสที่ดูเล็กแต่มีพลัง',
    ),
    TarotCardData(
      name: 'The Sapphire Bell',
      icon: Icons.notifications_active,
      fortune: 'สัญญาณสำคัญกำลังมา อย่าเมินข้อความหรือแจ้งเตือนเล็กๆ',
    ),
    TarotCardData(
      name: 'The Gentle Hammer',
      icon: Icons.handyman,
      fortune: 'งานซ่อมหรือแก้บั๊กจะผ่านได้ด้วยความนิ่งและทีละขั้น',
    ),
    TarotCardData(
      name: 'The Maple Train',
      icon: Icons.train,
      fortune: 'การเดินทางหรือการเปลี่ยนแผนกะทันหันจะพาไปเจอเรื่องดี',
    ),
    TarotCardData(
      name: 'The Prism Window',
      icon: Icons.window,
      fortune: 'มุมมองใหม่จะทำให้ปัญหาเดิมกลายเป็นเรื่องง่ายทันที',
    ),
    TarotCardData(
      name: 'The Velvet Dice',
      icon: Icons.casino,
      fortune: 'เสี่ยงแบบมีสติวันนี้มีลุ้น ได้ผลลัพธ์เกินที่ประเมินไว้',
    ),
    TarotCardData(
      name: 'The Solar Backpack',
      icon: Icons.backpack,
      fortune: 'ของที่เตรียมไว้ก่อนจะช่วยให้วันยุ่งๆ ผ่านไปอย่างมืออาชีพ',
    ),
    TarotCardData(
      name: 'The Crystal Smile',
      icon: Icons.sentiment_very_satisfied,
      fortune: 'พลังบวกของคุณจะส่งต่อคนรอบตัว และดึงโชคดีกลับมา',
    ),
  ];

  TarotCardData? _selectedCard;
  bool _isFrontVisible = false;

  void _drawCard(TarotCardData card) {
    final idx = _deck.indexOf(card);
    if (idx >= 0) {
      TarotHistoryStore.append(idx);
    }
    setState(() {
      _selectedCard = card;
      _isFrontVisible = false;
    });
  }

  void _onCardTap() {
    if (_selectedCard == null) {
      return;
    }
    setState(() {
      _isFrontVisible = !_isFrontVisible;
    });
  }

  Future<void> _onOpenFortuneFromCard() async {
    final card = _selectedCard;
    if (card == null || !_isFrontVisible) {
      return;
    }
    await showTarotFortuneModal(context, card);
  }

  void _onMenuSelected(String menuId) {
    Navigator.of(context).pop();
    switch (menuId) {
      case 'new_reading':
        setState(() {
          _selectedCard = null;
          _isFrontVisible = false;
        });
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
            builder: (context) => TarotHistoryPage(deck: _deck),
          ),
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = _selectedCard;

    return Scaffold(
      appBar: AppBar(
        title: const Text('สุ่มไพ่ดูดวงขำๆ'),
        centerTitle: true,
        backgroundColor: AppThemeConfig.appBarBg,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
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
                leading: const Icon(Icons.history),
                title: const Text('ประวัติการดู'),
                onTap: () => _onMenuSelected('recent'),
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
          Column(
            children: [
              Expanded(
                // One shared region: backdrop + scrollable card + deck pinned to the same bottom edge.
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: ColoredBox(color: AppThemeConfig.scaffoldBg),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: kDeckStripHeight,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: card == null
                                ? const _PlaceholderCard()
                                : _FlipTarotCard(
                                    card: card,
                                    isFrontVisible: _isFrontVisible,
                                    onTap: _onCardTap,
                                    onOpenFortune: _onOpenFortuneFromCard,
                                  ),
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
                        child: ColoredBox(
                          color: AppThemeConfig.scaffoldBg,
                          child: _DeckFanPicker(
                            deck: _deck,
                            onCardPicked: _drawCard,
                          ),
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
  }
}

class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('placeholder'),
      width: 320,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: _cardDecoration(),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.style, size: 70, color: Color(0xFFFF97BD)),
          SizedBox(height: 12),
          Text(
            'ปัดนิ้วที่ไพ่แล้วดึงขึ้น',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'ดึงพ้นกองเพื่อเลือกไพ่ แล้วแตะไพ่เพื่อ flip',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _DeckFanPicker extends StatefulWidget {
  const _DeckFanPicker({required this.deck, required this.onCardPicked});

  final List<TarotCardData> deck;
  final ValueChanged<TarotCardData> onCardPicked;

  @override
  State<_DeckFanPicker> createState() => _DeckFanPickerState();
}

class _DeckFanPickerState extends State<_DeckFanPicker>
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
                  child: _MiniDeckCard(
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
                              child: _MiniDeckCard(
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

class _MiniDeckCard extends StatelessWidget {
  const _MiniDeckCard({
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
    final innerLine = accent.withValues(alpha: 0.92);
    final fillInner = AppThemeConfig.cardBottom;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppThemeConfig.cardTop, AppThemeConfig.cardBottom],
        ),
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
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fillInner,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: innerLine, width: 1),
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 7,
                child: _deckOrnamentDot(innerLine),
              ),
              Positioned(
                bottom: 7,
                child: _deckOrnamentDot(innerLine),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: innerLine.withValues(alpha: 0.85),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: innerLine,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: innerLine.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _deckOrnamentDot(Color color) {
  return Container(
    width: 5,
    height: 5,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
    ),
  );
}

class _FlipTarotCard extends StatelessWidget {
  const _FlipTarotCard({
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
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: _TarotCardFront._faceAspect,
        child: ColoredBox(
          color: AppThemeConfig.cardBottom,
          child: const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 72, color: Color(0xFFC78A62)),
                  SizedBox(height: 16),
                  Text(
                    'ด้านหลังไพ่',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      color: Color(0xFFF4EAE1),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'แตะเพื่อดูคำทำนาย',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFFC8B5A8),
                      height: 1.4,
                    ),
                  ),
                ],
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
    if (asset != null) {
      return Container(
        width: _cardWidth,
        decoration: _cardDecoration(),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: _faceAspect,
          child: Stack(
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
          ),
        ),
      );
    }

    return Container(
      width: _cardWidth,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: _cardDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(card.icon, size: 72, color: Color(0xFFC78A62)),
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
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(24),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppThemeConfig.cardTop, AppThemeConfig.cardBottom],
    ),
    border: Border.all(
      color: const Color(0xFF8E6246).withValues(alpha: 0.85),
      width: 1.2,
    ),
    boxShadow: const [
      BoxShadow(color: Colors.black38, blurRadius: 16, offset: Offset(0, 8)),
    ],
  );
}

// --- Viewing history (persisted) ---

class TarotHistoryEntry {
  const TarotHistoryEntry({required this.cardIndex, required this.viewedAt});

  final int cardIndex;
  final DateTime viewedAt;

  Map<String, dynamic> toJson() => {
    'i': cardIndex,
    't': viewedAt.toIso8601String(),
  };

  static TarotHistoryEntry fromJson(Map<String, dynamic> j) {
    return TarotHistoryEntry(
      cardIndex: j['i'] as int,
      viewedAt: DateTime.parse(j['t'] as String),
    );
  }
}

class TarotHistoryStore {
  static const String _prefsKey = 'tarot_view_history_v1';
  static const int _maxEntries = 500;

  static Future<List<TarotHistoryEntry>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) {
        return [];
      }
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map(
            (e) =>
                TarotHistoryEntry.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } on PlatformException catch (_) {
      return [];
    } catch (_) {
      return [];
    }
  }

  static Future<void> append(int cardIndex) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await load();
      current.insert(
        0,
        TarotHistoryEntry(cardIndex: cardIndex, viewedAt: DateTime.now()),
      );
      if (current.length > _maxEntries) {
        current.removeRange(_maxEntries, current.length);
      }
      final encoded = jsonEncode(current.map((e) => e.toJson()).toList());
      await prefs.setString(_prefsKey, encoded);
    } on PlatformException catch (_) {
      // Channel not ready (e.g. embedder) — skip persisting.
    } catch (_) {
      // Ignore corrupt storage or other failures.
    }
  }
}

class TarotHistoryPage extends StatefulWidget {
  const TarotHistoryPage({super.key, required this.deck});

  final List<TarotCardData> deck;

  @override
  State<TarotHistoryPage> createState() => _TarotHistoryPageState();
}

class _TarotHistoryPageState extends State<TarotHistoryPage> {
  List<TarotHistoryEntry> _entries = [];
  bool _loading = true;
  bool _newestFirst = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final raw = await TarotHistoryStore.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _entries = raw;
      _loading = false;
    });
  }

  List<TarotHistoryEntry> get _sorted {
    final copy = List<TarotHistoryEntry>.from(_entries);
    copy.sort((a, b) {
      final c = a.viewedAt.compareTo(b.viewedAt);
      return _newestFirst ? -c : c;
    });
    return copy;
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} $hh:$min';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeConfig.scaffoldBg,
      appBar: AppBar(
        title: const Text('ประวัติการดู'),
        centerTitle: true,
        backgroundColor: AppThemeConfig.appBarBg,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'เรียงตามวันที่',
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _newestFirst = value == 'newest';
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'newest',
                child: Text('ใหม่ล่าสุดก่อน'),
              ),
              const PopupMenuItem<String>(
                value: 'oldest',
                child: Text('เก่าสุดก่อน'),
              ),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC78A62)),
            )
          : _entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'ยังไม่มีประวัติ\nเลือกไพ่จากเด็คเพื่อบันทึกที่นี่',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppThemeConfig.secondaryText.withValues(alpha: 0.9),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              itemCount: _sorted.length,
              itemBuilder: (context, index) {
                final entry = _sorted[index];
                final card =
                    entry.cardIndex >= 0 && entry.cardIndex < widget.deck.length
                    ? widget.deck[entry.cardIndex]
                    : null;
                return _HistoryGridTile(
                  card: card,
                  dateLabel: _formatDate(entry.viewedAt),
                );
              },
            ),
    );
  }
}

class _HistoryGridTile extends StatelessWidget {
  const _HistoryGridTile({required this.card, required this.dateLabel});

  final TarotCardData? card;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: card == null ? null : () => showTarotFortuneModal(context, card!),
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF19151B), Color(0xFF0D0C10)],
          ),
          border: Border.all(color: const Color(0xFF7A553D)),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: Icon(
                    card?.icon ?? Icons.help_outline,
                    size: 56,
                    color: const Color(0xFFC78A62),
                  ),
                ),
              ),
              Text(
                card?.name ?? 'ไม่พบไพ่',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFF4EAE1),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                dateLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppThemeConfig.secondaryText.withValues(alpha: 0.95),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
