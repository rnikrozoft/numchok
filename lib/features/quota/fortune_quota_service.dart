import 'package:shared_preferences/shared_preferences.dart';

class FortuneQuotaStatus {
  const FortuneQuotaStatus({
    required this.hasQuota,
    required this.cooldownRemaining,
  });

  final bool hasQuota;
  final Duration cooldownRemaining;
}

class FortuneQuotaService {
  FortuneQuotaService._();

  static const String _lastConsumedAtKey = 'fortune_quota_last_consumed_at';
  static const Duration _cooldown = Duration(days: 1);

  static Future<FortuneQuotaStatus> getStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastConsumedAtKey);
    if (raw == null || raw.isEmpty) {
      return const FortuneQuotaStatus(
        hasQuota: true,
        cooldownRemaining: Duration.zero,
      );
    }

    final consumedAt = DateTime.tryParse(raw);
    if (consumedAt == null) {
      return const FortuneQuotaStatus(
        hasQuota: true,
        cooldownRemaining: Duration.zero,
      );
    }

    final now = DateTime.now();
    final elapsed = now.difference(consumedAt);
    if (elapsed >= _cooldown) {
      return const FortuneQuotaStatus(
        hasQuota: true,
        cooldownRemaining: Duration.zero,
      );
    }

    return FortuneQuotaStatus(
      hasQuota: false,
      cooldownRemaining: _cooldown - elapsed,
    );
  }

  static Future<bool> consumeIfAvailable() async {
    final status = await getStatus();
    if (!status.hasQuota) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastConsumedAtKey, DateTime.now().toIso8601String());
    return true;
  }

  static Future<void> resetQuotaNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastConsumedAtKey);
  }
}
