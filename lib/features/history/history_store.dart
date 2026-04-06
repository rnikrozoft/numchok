import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'history_models.dart';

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
