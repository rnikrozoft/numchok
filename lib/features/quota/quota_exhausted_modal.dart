import 'dart:async';

import 'package:flutter/material.dart';

enum QuotaExhaustedAction { watchAd, topUp }

String _formatCooldown(Duration d) {
  final totalSeconds = d.inSeconds;
  if (totalSeconds <= 0) {
    return '00:00:00';
  }
  final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
  final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

Future<QuotaExhaustedAction?> showQuotaExhaustedModal(
  BuildContext context, {
  required Duration cooldownRemaining,
}) {
  return showModalBottomSheet<QuotaExhaustedAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF17131A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _QuotaExhaustedSheet(initialRemaining: cooldownRemaining),
  );
}

class _QuotaExhaustedSheet extends StatefulWidget {
  const _QuotaExhaustedSheet({required this.initialRemaining});

  final Duration initialRemaining;

  @override
  State<_QuotaExhaustedSheet> createState() => _QuotaExhaustedSheetState();
}

class _QuotaExhaustedSheetState extends State<_QuotaExhaustedSheet> {
  late Duration _remaining = widget.initialRemaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        final next = _remaining - const Duration(seconds: 1);
        _remaining = next.isNegative ? Duration.zero : next;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'โควต้าดูไพ่หมดแล้ว',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFF5E7DB),
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'โควต้าจะรีเซ็ตอีกใน ${_formatCooldown(_remaining)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFD1C0B3),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(QuotaExhaustedAction.watchAd),
            icon: const Icon(Icons.ondemand_video),
            label: const Text('ดูโฆษณาฟรี แล้วดูคำทำนายต่อ'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(QuotaExhaustedAction.topUp),
            icon: const Icon(Icons.payments_outlined),
            label: const Text('เติมเงิน'),
          ),
        ],
      ),
    );
  }
}
