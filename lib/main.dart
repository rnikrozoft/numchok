import 'package:flutter/material.dart';

import 'app/app.dart';
import 'features/notifications/engagement_notification_service.dart';
export 'app/app.dart' show NumchokApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Temporary disable notifications for now.
  await EngagementNotificationService.disableAllNotificationsTemporarily();
  runApp(const NumchokApp());
}
