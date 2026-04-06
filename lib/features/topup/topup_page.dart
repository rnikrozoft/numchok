import 'package:flutter/material.dart';

import '../../app/theme.dart';

class TopUpPage extends StatelessWidget {
  const TopUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeConfig.scaffoldBg,
      appBar: AppBar(
        title: const Text('เติมเงิน'),
        centerTitle: true,
        backgroundColor: AppThemeConfig.appBarBg,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1720),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF6F4D37)),
            ),
            child: const Text(
              'แนะนำแพ็กเกจแบบ “จำนวนครั้งดูคำทำนาย”\nเพื่อให้ผู้ใช้เข้าใจง่าย และใช้ได้ทันทีหลังชำระ',
              style: TextStyle(
                color: Color(0xFFE8D8CE),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _PackageCard(
            title: 'Mini Pack',
            subtitle: 'ปลดล็อกดูคำทำนาย 5 ครั้ง',
            priceText: '฿29',
            badgeText: 'เริ่มต้น',
            accent: Color(0xFF9E6C4A),
          ),
          const SizedBox(height: 12),
          const _PackageCard(
            title: 'Value Pack',
            subtitle: 'ปลดล็อกดูคำทำนาย 12 ครั้ง',
            priceText: '฿59',
            badgeText: 'คุ้มสุด',
            accent: Color(0xFFC78A62),
          ),
          const SizedBox(height: 12),
          const _PackageCard(
            title: 'Pro Pack',
            subtitle: 'ปลดล็อกดูคำทำนาย 30 ครั้ง + เอฟเฟกต์พิเศษ',
            priceText: '฿129',
            badgeText: 'พรีเมียม',
            accent: Color(0xFFE6B28A),
          ),
          const SizedBox(height: 16),
          const Text(
            'หมายเหตุ: หน้านี้เป็นดีไซน์ชั่วคราว ยังไม่เชื่อมระบบชำระเงินจริง',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.badgeText,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final String priceText;
  final String badgeText;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A141D), Color(0xFF0E0C11)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFF6EADF),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFFD8C7BB),
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                priceText,
                style: TextStyle(
                  color: accent,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ยังไม่เชื่อมระบบจ่ายเงินจริง (หน้าออกแบบชั่วคราว)'),
                    ),
                  );
                },
                child: const Text('ซื้อแพ็กเกจ'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
