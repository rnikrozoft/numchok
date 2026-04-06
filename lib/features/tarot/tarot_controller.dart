import '../../domain/tarot_card_data.dart';
import '../history/history_store.dart';
import 'data/tarot_deck.dart';

class TarotController {
  TarotCardData? _selectedCard;
  bool _isFrontVisible = false;

  List<TarotCardData> get deck => tarotDeck;
  TarotCardData? get selectedCard => _selectedCard;
  bool get isFrontVisible => _isFrontVisible;

  void drawCard(TarotCardData card) {
    final idx = tarotDeck.indexOf(card);
    if (idx >= 0) {
      TarotHistoryStore.append(idx);
    }
    _selectedCard = card;
    _isFrontVisible = false;
  }

  void toggleCardFace() {
    if (_selectedCard == null) {
      return;
    }
    _isFrontVisible = !_isFrontVisible;
  }

  void resetReading() {
    _selectedCard = null;
    _isFrontVisible = false;
  }
}
