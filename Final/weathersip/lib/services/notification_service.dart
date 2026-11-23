// lib/services/notification_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Handler background (Android/iOS): HARUS top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background: ${message.messageId}');
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// Pasang di MaterialApp(scaffoldMessengerKey: ...) agar SnackBar bisa
  /// ditampilkan dari service ini (dipakai di web saat tab sedang terbuka).
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// VAPID key web: Firebase Console > Project settings > Cloud Messaging
  /// > Web Push certificates > Key pair.
  static const String _webVapidKey = 'BJJ_50lNiAhu2O1UNNmXR0RRi9dfGW9xr6TQqZCDjOuxtMJeunF-HwnA0HRY6OCnGB4kkPVci9-gli-uyXadtwM';

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'weathersip_hydration',
    'Pengingat Minum',
    description: 'Notifikasi pengingat minum dan tips hidrasi',
    importance: Importance.high,
  );

  String? token;

  bool get _isMobile =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> init() async {
    // Desktop (Windows/Linux/macOS) tidak dipakai untuk notifikasi.
    if (!kIsWeb && !_isMobile) return;

    try {
      // 1. Izin notifikasi
      await _fcm.requestPermission(alert: true, badge: true, sound: true);

      // 2. Notifikasi lokal (hanya Android/iOS)
      if (!kIsWeb) {
        await _local.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          ),
        );
        await _local
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(_channel);
      }

      // 3. Token FCM (web wajib memakai VAPID key)
      // ignore: deprecated_member_use
      token = await _fcm.getToken(vapidKey: kIsWeb ? _webVapidKey : null);
      debugPrint('FCM token: $token');
      // ignore: deprecated_member_use
      _fcm.onTokenRefresh.listen((t) => token = t);

      // 4. Handler pesan
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
            firebaseMessagingBackgroundHandler);
      }
      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen((m) {
        debugPrint('Notifikasi diklik: ${m.data}');
      });
    } catch (e) {
      // Jangan sampai gagal notifikasi membuat aplikasi tidak bisa dibuka.
      debugPrint('NotificationService init gagal: $e');
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;

    if (kIsWeb) {
      messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('${n.title ?? ''}\n${n.body ?? ''}')),
      );
      return;
    }

    await _local.show(
      id: n.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}