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
