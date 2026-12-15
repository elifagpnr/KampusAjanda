import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/event.dart';

/// Etkinlik hatırlatma bildirimleri (Elif).
/// Öğrenci "Katılıyorum" deyince etkinlikten [reminderMinutes] dakika önce
/// (varsayılan 1 gün) telefona bildirim planlanır; "Geri al"da iptal edilir.
/// Bildirim telefonun kendisinde planlanır, internet gerekmez.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Hangi etkinliğe hangi ayarla bildirim kuruldu (aynısını tekrar kurmamak için).
  final _scheduled = <String, String>{};

  /// Demo videosu için: --dart-define=DEMO_REMINDER_SECONDS=10 verilirse
  /// bildirim 1 gün önce değil, katıldıktan 10 saniye sonra gelir.
  static const _demoSeconds = int.fromEnvironment('DEMO_REMINDER_SECONDS');

  /// İlk kullanımda bir kez hazırlanır (main.dart'a dokunmamak için).
  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul')); // uygulama YTÜ'ye özel

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    // Android 13+ bildirim izni ister; kullanıcı bir kez "İzin ver" der.
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  /// Etkinlik kimliğinden (yazı) bildirim numarası (sayı) üretir.
  /// Aynı etkinlik her zaman aynı numarayı alır, böylece iptal edilebilir.
  static int idFor(String eventId) =>
      eventId.codeUnits.fold(7, (h, c) => (h * 31 + c) & 0x7fffffff);

  Future<void> scheduleReminder(Event event, {int reminderMinutes = 1440}) async {
    if (kIsWeb) return; // Chrome'da planlı bildirim yok; telefonda / emülatörde çalışır.
    try {
      await _schedule(event, reminderMinutes);
    } catch (e) {
      // Bildirim kurulamazsa katılım yine de geçerli; sadece uyarı yazılır.
      debugPrint('Bildirim planlanamadı: $e');
    }
  }

  Future<void> _schedule(Event event, int reminderMinutes) async {
    await _init();

    final now = tz.TZDateTime.now(tz.local);
    final when = _demoSeconds > 0
        ? now.add(const Duration(seconds: _demoSeconds))
        : tz.TZDateTime.from(event.startTime, tz.local)
            .subtract(Duration(minutes: reminderMinutes));
    if (when.isBefore(now)) return; // hatırlatma zamanı geçmişse planlanmaz

    _scheduled[event.id] = _keyOf(event, reminderMinutes);
    await _plugin.zonedSchedule(
      id: idFor(event.id),
      scheduledDate: when,
      title: 'Hatırlatma: ${event.title}',
      body: '${_hhmm(event.startTime)} · ${event.location}',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'event_reminders', // kanal kimliği
          'Etkinlik hatırlatmaları', // telefon ayarlarında görünen ad
          channelDescription: 'Katıldığın etkinliklerden önce hatırlatır',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      // inexact: tam saniyesinde değil, birkaç dakika oynayabilir; ama özel
      // "kesin alarm" izni gerektirmez.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Uygulama açıkken etkinlik bilgisi değişince çağrılır (bkz. reminder_sync.dart).
  /// Saat, ad, yer ya da hatırlatma süresi değiştiyse bildirimi yeniden kurar;
  /// hiçbir şey değişmediyse dokunmaz.
  Future<void> syncReminder(Event event, int reminderMinutes) async {
    if (kIsWeb || _demoSeconds > 0) return; // demo modunda her seferinde 10 sn sonraya kurmasın
    if (_scheduled[event.id] == _keyOf(event, reminderMinutes)) return;
    await scheduleReminder(event, reminderMinutes: reminderMinutes);
  }

  static String _keyOf(Event e, int minutes) =>
      '${e.startTime.toIso8601String()}|${e.title}|${e.location}|$minutes';

  Future<void> cancelReminder(String eventId) async {
    if (kIsWeb) return;
    _scheduled.remove(eventId);
    try {
      await _init();
      await _plugin.cancel(id: idFor(eventId));
    } catch (e) {
      debugPrint('Bildirim iptal edilemedi: $e');
    }
  }

  static String _hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Uygulamanın her yerinde kullanılacak tek NotificationService.
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);
