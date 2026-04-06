import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../domain/tarot_card_data.dart';
import '../tarot/data/tarot_deck.dart';
import '../tarot/widgets/fortune_modal.dart';
import 'history_models.dart';
import 'history_store.dart';

class TarotHistoryPage extends StatefulWidget {
  const TarotHistoryPage({super.key});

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
                    entry.cardIndex >= 0 && entry.cardIndex < tarotDeck.length
                    ? tarotDeck[entry.cardIndex]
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
