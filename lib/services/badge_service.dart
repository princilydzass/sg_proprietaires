import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class BadgeService {
  BadgeService._();

  static Future<void> mettreAJour(int nonLus) async {
    try {
      if (await AppBadgePlus.isSupported()) await AppBadgePlus.updateBadge(nonLus);
    } catch (_) {}
  }

  static Future<void> toutEffacer() async {
    try {
      await FlutterLocalNotificationsPlugin().cancelAll();
    } catch (_) {}
    await mettreAJour(0);
  }
}
