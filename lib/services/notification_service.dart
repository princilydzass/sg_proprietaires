import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _messageArrierePlan(RemoteMessage message) async {
  debugPrint('Notification reçue en arrière-plan');
}

class NotificationService {
  NotificationService._();

  /// Enregistre le jeton FCM sur la fiche du propriétaire (lu par le logiciel du bureau)
  static Future<void> initialize(String docId) async {
    try {
      final messaging = FirebaseMessaging.instance;
      FirebaseMessaging.onBackgroundMessage(_messageArrierePlan);
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await messaging.getToken();
      if (token != null) {
        await FirebaseFirestore.instance.collection('proprietaires').doc(docId).update({'fcmToken': token});
      }
      messaging.onTokenRefresh.listen((t) {
        FirebaseFirestore.instance.collection('proprietaires').doc(docId).update({'fcmToken': t});
      });
    } catch (e) {
      debugPrint('FCM : $e');
    }
  }
}
