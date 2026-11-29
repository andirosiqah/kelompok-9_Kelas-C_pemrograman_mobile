// lib/services/notification_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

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
  /// Navigator global, dipakai untuk menutup layar yang sedang terbuka.
static final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

/// Tab tujuan setelah notifikasi diklik: 0 Home, 1 History, 2 Friends, 3 Profil.
/// null = tidak ada permintaan. MainNavigationScreen membaca lalu mengosongkannya.
static final ValueNotifier<int?> requestedTab = ValueNotifier<int?>(null);

static const Map<String, int> _tabByScreen = {
  'home': 0,
  'history': 1,
  'friends': 2,
  'profile': 3,
};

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
        // Zona waktu untuk notifikasi terjadwal. Jadwal dihitung dari jam
        // lokal perangkat lalu dikonversi ke UTC (Indonesia tanpa DST).
        tzdata.initializeTimeZones();
        tz.setLocalLocation(tz.UTC);

        await _local.initialize(
  settings: const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  ),
  onDidReceiveNotificationResponse: (response) =>
      _handleTap(response.payload),
);

// Aplikasi dibuka dari kondisi tertutup lewat notifikasi lokal
final launch = await _local.getNotificationAppLaunchDetails();
if (launch?.didNotificationLaunchApp ?? false) {
  _handleTap(launch!.notificationResponse?.payload);
}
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
      _fcm.onTokenRefresh.listen((t) {
    token = t;
  saveTokenForCurrentUser();
});

// Simpan token setiap ada pengguna login (login, register, atau sesi lama).
FirebaseAuth.instance.authStateChanges().listen((user) {
  if (user != null) saveTokenForCurrentUser();
});

      // 4. Handler pesan
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
            firebaseMessagingBackgroundHandler);
      }
      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp
    .listen((m) => _handleTap(m.data['screen']?.toString()));

// Aplikasi dibuka dari kondisi tertutup lewat notifikasi push
final initial = await _fcm.getInitialMessage();
if (initial != null) _handleTap(initial.data['screen']?.toString());
    } catch (e) {
      // Jangan sampai gagal notifikasi membuat aplikasi tidak bisa dibuka.
      debugPrint('NotificationService init gagal: $e');
    }
  }
  /// Menyimpan token FCM perangkat ini ke dokumen users/{uid}.
Future<void> saveTokenForCurrentUser() async {
  final user = FirebaseAuth.instance.currentUser;
  final t = token;
  if (user == null || t == null) return;
  try {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': t,
      'fcmPlatform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (e) {
    debugPrint('Simpan token FCM gagal: $e');
  }
}

/// Menghapus token dari akun yang sedang login (dipanggil saat logout).
Future<void> removeTokenFromCurrentUser() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  try {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': FieldValue.delete(),
    }, SetOptions(merge: true));
  } catch (e) {
    debugPrint('Hapus token FCM gagal: $e');
  }
}
  void _handleTap(String? screen) {
  navigatorKey.currentState?.popUntil((r) => r.isFirst);
  requestedTab.value = _tabByScreen[screen] ?? 0;
}
    /// Notifikasi "target harian tercapai". Di web tampil sebagai SnackBar,
  /// di Android/iOS sebagai notifikasi lokal.
  Future<void> showGoalReached({
    required int consumedMl,
    required int goalMl,
  }) async {
    const title = 'Target hari ini tercapai 🎉';
    final body =
        'Kamu sudah minum $consumedMl ml dari target $goalMl ml. Pertahankan!';

    if (kIsWeb || !_isMobile) {
      messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('$title\n$body')),
      );
      return;
    }

    await _local.show(
      id: 9001,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: 'home',
    );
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
      payload: message.data['screen']?.toString(),
    );
  }
  
  // ---------------------------------------------------------------------
  // Pengingat minum terjadwal (notifikasi lokal, tidak butuh server)
  // ---------------------------------------------------------------------
  static const int _reminderBaseId = 1000;
  static const int _maxReminderSlots = 48;

  static const List<(String, String)> _reminderMessages = [
    ('Waktunya minum 💧', 'Segelas air sekarang bikin tubuhmu tetap segar.'),
    ('Yuk, minum dulu', 'Jangan tunggu haus, cairan tubuhmu perlu diisi.'),
    ('Hidrasi check!', 'Sudah minum berapa gelas hari ini?'),
    ('Tetap terhidrasi', 'Minum air sekarang, fokusmu akan lebih terjaga.'),
  ];

  /// Membatalkan semua pengingat minum terjadwal.
  Future<void> cancelReminders() async {
    if (kIsWeb || !_isMobile) return;
    for (var i = 0; i < _maxReminderSlots; i++) {
      await _local.cancel(id: _reminderBaseId + i);
    }
  }

  /// Menjadwalkan pengingat harian dari [start] sampai [end] setiap
  /// [intervalHours] jam. Jadwal lama dibatalkan dulu.
  ///
  /// Mengembalikan jumlah pengingat yang dijadwalkan, atau -1 jika platform
  /// tidak mendukung (web/desktop).
  Future<int> scheduleDailyReminders({
    required TimeOfDay start,
    required TimeOfDay end,
    required int intervalMinutes,
  }) async {
    if (kIsWeb || !_isMobile) return -1;

    await cancelReminders();

    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    final startMin = start.hour * 60 + start.minute;
    final endMin = end.hour * 60 + end.minute;
    if (endMin < startMin || intervalMinutes < 30) return 0;

    final now = DateTime.now();
    var count = 0;
    for (var m = startMin;
        m <= endMin && count < _maxReminderSlots;
        m += intervalMinutes) {
      var when = DateTime(now.year, now.month, now.day, m ~/ 60, m % 60);
      if (!when.isAfter(now)) when = when.add(const Duration(days: 1));

      final msg = _reminderMessages[count % _reminderMessages.length];
      await _local.zonedSchedule(
        id: _reminderBaseId + count,
        title: msg.$1,
        body: msg.$2,
        scheduledDate: tz.TZDateTime.from(when, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'home',
      );
      count++;
    }
    return count;
  }
}