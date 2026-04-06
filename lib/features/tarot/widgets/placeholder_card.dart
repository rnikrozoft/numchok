import 'package:flutter/material.dart';

import 'card_decoration.dart';

class PlaceholderCard extends StatelessWidget {
  const PlaceholderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('placeholder'),
      width: 320,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: tarotCardDecoration(),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.style, size: 70, color: Color(0xFFFF97BD)),
          SizedBox(height: 12),
          Text(
            'ปัดนิ้วที่ไพ่แล้วดึงขึ้น',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'ดึงพ้นกองเพื่อเลือกไพ่ แล้วแตะไพ่เพื่อ flip',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
