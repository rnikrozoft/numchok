import 'package:flutter/material.dart';

import '../features/tarot/tarot_page.dart';
import 'theme.dart';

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
