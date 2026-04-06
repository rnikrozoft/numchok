import 'package:flutter/material.dart';

import '../../../domain/tarot_card_data.dart';

const List<TarotCardData> tarotDeck = [
  TarotCardData(
    name: 'The Magician',
    icon: Icons.auto_awesome,
    fortune:
        'พลังสร้างสรรค์พร้อมลงมือ — วันนี้ความตั้งใจจะจับของเป็นรูปเป็นร่างได้ง่ายขึ้น',
    isRare: true,
    // faceAsset: 'assets/cards/the-magician.jpg',
  ),
  TarotCardData(
    name: 'The Sleep Priestess',
    icon: Icons.bedtime,
    fortune: 'จักรวาลบอกให้พัก 15 นาที แล้วปัญหายากๆ จะง่ายขึ้นแบบงงๆ',
  ),
  TarotCardData(
    name: 'Wheel of Wi-Fi',
    icon: Icons.wifi,
    fortune: 'อินเทอร์เน็ตจะใจดี งานไหลลื่น แต่ระวังเผลอไถฟีดเกินเวลา',
  ),
  TarotCardData(
    name: 'The Cat of Destiny',
    icon: Icons.pets,
    fortune: 'จะเจอความน่ารักฮีลใจ และมีคนอยากชวนคุยเรื่องแมว',
  ),
  TarotCardData(
    name: 'The Snack Tower',
    icon: Icons.cookie,
    fortune: 'พลังงานเพิ่มทันทีเมื่อมีของกิน ระวังสั่งขนมเกินความจำเป็น',
  ),
  TarotCardData(
    name: 'The Keyboard Knight',
    icon: Icons.keyboard,
    fortune: 'งานที่ค้างจะเสร็จไวแบบคอมโบติด ขอแค่เริ่มพิมพ์บรรทัดแรก',
  ),
  TarotCardData(
    name: 'The Chill Sun',
    icon: Icons.wb_sunny,
    fortune: 'เป็นวันที่เหมาะกับการยิ้มให้ตัวเอง เรื่องเล็กๆ จะกลายเป็นโชคดี',
  ),
  TarotCardData(
    name: 'The Lucky Umbrella',
    icon: Icons.umbrella,
    fortune: 'ฝนที่ดูเหมือนอุปสรรคจะพาไปเจอโอกาสใหม่แบบไม่คาดคิด',
  ),
  TarotCardData(
    name: 'The Coffee Comet',
    icon: Icons.coffee,
    fortune: 'คาเฟอีนแก้วนี้จะพาไอเดียพุ่งแรง งานที่ตันจะเริ่มไหล',
  ),
  TarotCardData(
    name: 'The Quiet Compass',
    icon: Icons.explore,
    fortune: 'เลือกทางที่ใจสงบที่สุด แล้วผลลัพธ์จะดีเกินกว่าที่คาด',
  ),
  TarotCardData(
    name: 'The Bubble Shield',
    icon: Icons.shield_moon,
    fortune: 'วันนี้พลังป้องกันดีมาก เรื่องจุกจิกจะผ่านไปแบบเบาๆ',
  ),
  TarotCardData(
    name: 'The Moon Playlist',
    icon: Icons.music_note,
    fortune: 'เพลงที่เปิดจะพอดีกับอารมณ์ และช่วยฮีลใจอย่างไม่น่าเชื่อ',
  ),
  TarotCardData(
    name: 'The Paper Crane',
    icon: Icons.send,
    fortune: 'ข้อความเล็กๆ ที่ส่งไปวันนี้อาจกลายเป็นจุดเริ่มต้นที่ดี',
  ),
  TarotCardData(
    name: 'The Pixel Lantern',
    icon: Icons.light_mode,
    fortune: 'สิ่งที่สับสนจะชัดขึ้นเมื่อคุณยอมช้าลงอีกนิด',
  ),
  TarotCardData(
    name: 'The Mango Star',
    icon: Icons.local_florist,
    fortune: 'มีเกณฑ์ได้ของอร่อยฟรี หรือมีคนแชร์ของโปรดให้',
  ),
  TarotCardData(
    name: 'The Calm Thunder',
    icon: Icons.thunderstorm,
    fortune: 'งานด่วนจะมาเร็ว แต่คุณจะจัดการได้นิ่งกว่าทุกครั้ง',
  ),
  TarotCardData(
    name: 'The Silver Key',
    icon: Icons.key,
    fortune: 'คำตอบที่หาอยู่จะโผล่มาในจังหวะที่ไม่คาดคิด',
  ),
  TarotCardData(
    name: 'The Blue Bicycle',
    icon: Icons.pedal_bike,
    fortune: 'การขยับตัวเล็กๆ วันนี้จะทำให้พลังงานโดยรวมดีขึ้นมาก',
  ),
  TarotCardData(
    name: 'The Tiny Dragon',
    icon: Icons.whatshot,
    fortune: 'ความกล้าก้อนเล็กจะจุดไฟให้โปรเจกต์ใหญ่เดินต่อได้',
    isRare: true,
  ),
  TarotCardData(
    name: 'The Stardust Letter',
    icon: Icons.mark_email_read,
    fortune: 'จะได้รับข่าวที่รอมานาน หรือได้คำตอบที่ทำให้โล่งใจ',
  ),
  TarotCardData(
    name: 'The Honey Clock',
    icon: Icons.schedule,
    fortune: 'จังหวะเวลาวันนี้ดีมาก นัดหมายและแผนจะลงตัวเป็นพิเศษ',
  ),
  TarotCardData(
    name: 'The Neon Bridge',
    icon: Icons.compare_arrows,
    fortune: 'ความสัมพันธ์หรือดีลสำคัญจะเชื่อมกันได้อย่างราบรื่น',
  ),
  TarotCardData(
    name: 'The Wind Notebook',
    icon: Icons.menu_book,
    fortune: 'ไอเดียที่จดวันนี้จะกลายเป็นของจริงในไม่ช้า',
  ),
  TarotCardData(
    name: 'The Comfy Hoodie',
    icon: Icons.checkroom,
    fortune: 'เลือกความสบายก่อน แล้วประสิทธิภาพจะดีขึ้นแบบแปลกใจ',
  ),
  TarotCardData(
    name: 'The Golden Earbuds',
    icon: Icons.headphones,
    fortune: 'ได้ยินคำแนะนำดีๆ จากคนรอบตัว ลองเปิดใจฟังดู',
  ),
  TarotCardData(
    name: 'The Spiral Shell',
    icon: Icons.waves,
    fortune: 'กลับไปทบทวนพื้นฐานอีกครั้ง แล้วทุกอย่างจะเรียงตัวใหม่',
  ),
  TarotCardData(
    name: 'The Lantern Cat',
    icon: Icons.nightlight,
    fortune: 'ค่ำคืนนี้เหมาะกับการพักใจ แล้วคำตอบจะโผล่มาเอง',
  ),
  TarotCardData(
    name: 'The Glacier Mint',
    icon: Icons.ac_unit,
    fortune: 'ใจเย็นเข้าไว้ แล้วสถานการณ์ร้อนๆ จะคลี่คลายอย่างนุ่มนวล',
  ),
  TarotCardData(
    name: 'The Rocket Pen',
    icon: Icons.edit_note,
    fortune: 'สิ่งที่เขียนหรือพรีเซนต์วันนี้มีแววโดดเด่นเกินคาด',
  ),
  TarotCardData(
    name: 'The Cherry Portal',
    icon: Icons.open_in_new,
    fortune: 'ประตูบานใหม่กำลังเปิด ลองรับโอกาสที่ดูเล็กแต่มีพลัง',
    isRare: true,
  ),
  TarotCardData(
    name: 'The Sapphire Bell',
    icon: Icons.notifications_active,
    fortune: 'สัญญาณสำคัญกำลังมา อย่าเมินข้อความหรือแจ้งเตือนเล็กๆ',
  ),
  TarotCardData(
    name: 'The Gentle Hammer',
    icon: Icons.handyman,
    fortune: 'งานซ่อมหรือแก้บั๊กจะผ่านได้ด้วยความนิ่งและทีละขั้น',
  ),
  TarotCardData(
    name: 'The Maple Train',
    icon: Icons.train,
    fortune: 'การเดินทางหรือการเปลี่ยนแผนกะทันหันจะพาไปเจอเรื่องดี',
  ),
  TarotCardData(
    name: 'The Prism Window',
    icon: Icons.window,
    fortune: 'มุมมองใหม่จะทำให้ปัญหาเดิมกลายเป็นเรื่องง่ายทันที',
    isRare: true,
  ),
  TarotCardData(
    name: 'The Velvet Dice',
    icon: Icons.casino,
    fortune: 'เสี่ยงแบบมีสติวันนี้มีลุ้น ได้ผลลัพธ์เกินที่ประเมินไว้',
  ),
  TarotCardData(
    name: 'The Solar Backpack',
    icon: Icons.backpack,
    fortune: 'ของที่เตรียมไว้ก่อนจะช่วยให้วันยุ่งๆ ผ่านไปอย่างมืออาชีพ',
  ),
  TarotCardData(
    name: 'The Crystal Smile',
    icon: Icons.sentiment_very_satisfied,
    fortune: 'พลังบวกของคุณจะส่งต่อคนรอบตัว และดึงโชคดีกลับมา',
  ),
];
