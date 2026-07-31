import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background: ${message.messageId}');
}

/// Yerel zamanlanmış + (opsiyonel) FCM bildirimleri.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const fortuneReadyId = 1001;
  static const quotaRenewId = 1002;
  static const _channelId = 'falci_baba_alerts';
  static const _pendingAtKey = 'fortune_ready_at_ms';
  static const _pendingActiveKey = 'fortune_ready_pending';

  final _local = FlutterLocalNotificationsPlugin();
  FirebaseMessaging? _messaging;
  var _localReady = false;
  var _tzReady = false;

  /// Bildirime dokunulunca (ör. fortune_ready).
  void Function(String? payload)? onNotificationTap;

  static const payloadFortuneReady = 'fortune_ready';

  Future<void> initLocal() async {
    if (_localReady) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (response) {
        onNotificationTap?.call(response.payload);
      },
    );
    final androidPlugin = _local.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Exact alarm ayar ekranını açılışta açma — ANR / donma riski
    try {
      await androidPlugin?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Bildirim izni: $e');
    }
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'Fal bildirimleri',
        description: 'Fal hazır ve hak yenileme',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    _localReady = true;

    try {
      final launch = await _local.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        final payload = launch!.notificationResponse?.payload;
        // Bir kare sonra: navigator hazır olsun
        Future<void>.delayed(const Duration(milliseconds: 600), () {
          onNotificationTap?.call(payload);
        });
      }
    } catch (e) {
      debugPrint('Launch notification: $e');
    }
  }

  Future<void> initFcm() async {
    await initLocal();
    try {
      _messaging = FirebaseMessaging.instance;
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final settings = await _messaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM izin: ${settings.authorizationStatus}');
      final token = await _messaging!.getToken();
      debugPrint('FCM token: $token');
      FirebaseMessaging.onMessage.listen(_showFromRemote);
    } catch (e) {
      debugPrint('FCM init atlandı: $e');
    }
  }

  void _ensureTz() {
    if (_tzReady) return;
    // Ağır: yalnızca zamanlama anında (açılışta değil)
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    } catch (_) {}
    _tzReady = true;
  }

  Future<void> _showFromRemote(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;
    await _showNow(
      id: n.hashCode,
      title: n.title ?? 'FALCI BABA',
      body: n.body ?? 'Fincanın soğudu, falın hazır!',
    );
  }

  Future<void> showLocalDemo() async {
    await initLocal();
    await _showNow(
      id: 1,
      title: 'FALCI BABA',
      body: 'Fincanın soğudu, falın hazır canım!',
    );
  }

  /// Uygulama arkaya alınırken: “bakılıyor” bildirimi (kullanıcı görsün).
  static const waitingId = 1000;

  Future<void> showWaitingOngoing() async {
    await initLocal();
    await _local.show(
      id: waitingId,
      title: 'FALCI BABA',
      body: 'Fincanına bakıyorum… hazır olunca haber vereceğim.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Fal bildirimleri',
          channelDescription: 'Fal hazır ve hak yenileme bildirimleri',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          playSound: false,
          category: AndroidNotificationCategory.status,
          showWhen: false,
        ),
      ),
    );
  }

  Future<void> cancelWaitingOngoing() async {
    if (!_localReady) return;
    await _local.cancel(id: waitingId);
  }

  Future<void> showFortuneReadyNow() async {
    await initLocal();
    await _clearPendingPrefs();
    await cancelWaitingOngoing();
    await _local.cancel(id: fortuneReadyId);
    await _showNow(
      id: fortuneReadyId,
      title: 'FALCI BABA',
      body: 'Fincanın soğudu, falın hazır canım!',
      payload: payloadFortuneReady,
    );
  }

  /// Uygulama açılınca / ön plana gelince: süre dolduysa bildirimi şimdi göster.
  Future<bool> deliverPendingFortuneReadyIfDue({bool force = false}) async {
    await initLocal();
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getBool(_pendingActiveKey) ?? false;
    if (!pending) return false;
    final atMs = prefs.getInt(_pendingAtKey);
    if (atMs == null) return false;
    final due = DateTime.fromMillisecondsSinceEpoch(atMs);
    if (!force && DateTime.now().isBefore(due)) return false;
    await showFortuneReadyNow();
    return true;
  }

  Future<void> scheduleFortuneReady(DateTime when) async {
    await initLocal();
    _ensureTz();
    // Exact alarm izni yalnızca fal beklerken (açılışta değil)
    try {
      final androidPlugin = _local.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Exact alarm izni: $e');
    }
    await _local.cancel(id: fortuneReadyId);
    final now = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pendingActiveKey, true);
    await prefs.setInt(_pendingAtKey, when.millisecondsSinceEpoch);

    if (!when.isAfter(now.add(const Duration(seconds: 2)))) {
      await showFortuneReadyNow();
      return;
    }
    final ok = await _schedule(
      id: fortuneReadyId,
      when: when,
      title: 'FALCI BABA',
      body: 'Fincanın soğudu, falın hazır canım!',
      payload: payloadFortuneReady,
    );
    if (!ok) {
      debugPrint('Fal bildirimi zamanlanamadı — pending olarak bırakıldı');
    }
  }

  Future<void> cancelFortuneReady() async {
    if (!_localReady) await initLocal();
    await _local.cancel(id: fortuneReadyId);
    await cancelWaitingOngoing();
    await _clearPendingPrefs();
  }

  Future<void> _clearPendingPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingAtKey);
    await prefs.setBool(_pendingActiveKey, false);
  }

  Future<void> scheduleQuotaRenew(DateTime when) async {
    await initLocal();
    _ensureTz();
    await _local.cancel(id: quotaRenewId);
    if (when.isBefore(DateTime.now().add(const Duration(seconds: 5)))) {
      return;
    }
    await _schedule(
      id: quotaRenewId,
      when: when,
      title: 'FALCI BABA',
      body: 'Günlük fal hakkın yenilendi. Fincanını getir canım!',
    );
  }

  Future<void> cancelQuotaRenew() async {
    if (!_localReady) return;
    await _local.cancel(id: quotaRenewId);
  }

  Future<void> _showNow({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await _local.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
      payload: payload,
    );
  }

  /// true = en az bir mod ile zamanlandı.
  Future<bool> _schedule({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    String? payload,
  }) async {
    _ensureTz();
    // DateTime.now() duvar saati → aynı bileşenlerle İstanbul TZ
    // (cihaz TR’deyse doğru; ofset sapmasın diye from kullan)
    final tzWhen = tz.TZDateTime.from(when, tz.local);
    if (!tzWhen.isAfter(tz.TZDateTime.now(tz.local))) {
      await _showNow(id: id, title: title, body: body, payload: payload);
      await _clearPendingPrefs();
      return true;
    }

    const modes = <AndroidScheduleMode>[
      AndroidScheduleMode.alarmClock,
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ];

    for (final mode in modes) {
      try {
        await _local.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzWhen,
          notificationDetails: _details,
          androidScheduleMode: mode,
          payload: payload,
        );
        debugPrint('Bildirim zamanlandı ($mode): $tzWhen (id=$id)');
        return true;
      } catch (e) {
        debugPrint('Bildirim $mode başarısız: $e');
      }
    }
    return false;
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Fal bildirimleri',
      channelDescription: 'Fal hazır ve hak yenileme bildirimleri',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
      ticker: 'Falın hazır',
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: true,
    ),
  );
}
