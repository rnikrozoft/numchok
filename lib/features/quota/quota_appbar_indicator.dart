import 'dart:async';

import 'package:flutter/material.dart';

import 'fortune_quota_service.dart';

class QuotaAppBarIndicator extends StatefulWidget {
  const QuotaAppBarIndicator({super.key});

  @override
  State<QuotaAppBarIndicator> createState() => _QuotaAppBarIndicatorState();
}

class _QuotaAppBarIndicatorState extends State<QuotaAppBarIndicator> {
  FortuneQuotaStatus _status = const FortuneQuotaStatus(
    hasQuota: true,
    cooldownRemaining: Duration.zero,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final status = await FortuneQuotaService.getStatus();
    if (!mounted) {
      return;
    }
    setState(() {
      _status = status;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final totalSeconds = d.inSeconds <= 0 ? 0 : d.inSeconds;
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final hasQuota = _status.hasQuota;
    final icon = hasQuota ? Icons.bolt : Icons.hourglass_top_rounded;
    final text = hasQuota ? '1/1' : _format(_status.cooldownRemaining);

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFFE6B28A)),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFFE6B28A),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
