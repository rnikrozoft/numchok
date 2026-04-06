import 'package:flutter/foundation.dart';

import '../../domain/tarot_card_data.dart';
import 'tarot_controller.dart';

class TarotPageController extends ChangeNotifier {
  final TarotController _controller = TarotController();

  List<TarotCardData> get deck => _controller.deck;
  TarotCardData? get selectedCard => _controller.selectedCard;
  bool get isFrontVisible => _controller.isFrontVisible;

  void drawCard(TarotCardData card) {
    _controller.drawCard(card);
    notifyListeners();
  }

  void toggleCardFace() {
    _controller.toggleCardFace();
    notifyListeners();
  }

  void resetReading() {
    _controller.resetReading();
    notifyListeners();
  }
}
