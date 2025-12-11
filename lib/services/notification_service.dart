import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:adhan/adhan.dart';
import 'dart:math';

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = 
      FlutterLocalNotificationsPlugin();

  // Daftar doa dan motivasi
  static const List<String> prayerMotivations = [
    "Shalat adalah tiang agama. Tegakkanlah dengan khusyuk! 🤲",
    "Ingatlah Allah dengan shalat, niscaya Allah akan mengingatmu. 🕌",
    "Barangsiapa menjaga shalatnya, maka shalat itu akan menjadi cahaya baginya. ✨",
    "Shalat adalah mi'raj orang mukmin. Nikmati pertemuan dengan Allah. 🌙",
    "Jangan tunda shalatmu, jadikan ia prioritas utama. ⏰",
    "Shalat tepat waktu adalah kebahagiaan dunia dan akhirat. 🌟",
    "Rasulullah SAW bersabda: Shalat adalah cahaya. 💡",
  ];

  static const Map<String, String> prayerDuas = {
    'Subuh': 'اللَّهُمَّ بَارِكْ لَنَا فِي يَوْمِنَا\n(Ya Allah, berkahilah hari kami)',
    'Dzuhur': 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ\n(Ya Allah, bantulah aku untuk berdzikir dan bersyukur)',
    'Ashar': 'رَبِّ اغْفِرْ لِي\n(Ya Tuhanku, ampunilah aku)',
    'Maghrib': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذِهِ اللَّيْلَةِ\n(Ya Allah, aku memohon kebaikan malam ini)',
    'Isya': 'اللَّهُمَّ أَجِرْنِي مِنَ النَّارِ\n(Ya Allah, lindungilah aku dari api neraka)',
  };

  Future<void> init() async {
    print('🔧 Starting notification service initialization...');
    
    // Initialize timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    print('✅ Timezone initialized: Asia/Jakarta');

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    final initialized = await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    print('✅ Plugin initialized: $initialized');

    // Request permissions for Android 13+
    final permissionGranted = await _requestPermissions();
    print('✅ Permissions requested: $permissionGranted');
    
    // Create notification channel with sound
    await _createNotificationChannel();
    print('✅ Notification channel created');
    
    print('🎉 Notification service initialization complete!');
  }

  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'prayer_channel',
      'Prayer Notifications',
      description: 'Notifications for prayer times',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      sound: RawResourceAndroidNotificationSound('adhan'), // ✅ Suara adhan
      enableLights: true,
      showBadge: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<bool> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation == null) {
      print('❌ Android implementation is null');
      return false;
    }

    final notificationPermission = await androidImplementation.requestNotificationsPermission();
    print('📱 Notification permission: $notificationPermission');
    
    final exactAlarmPermission = await androidImplementation.requestExactAlarmsPermission();
    print('⏰ Exact alarm permission: $exactAlarmPermission');
    
    return notificationPermission ?? false;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    print('Notification tapped: ${response.payload}');
  }

  // Schedule notifikasi untuk semua waktu shalat
  Future<void> schedulePrayerNotifications(
    PrayerTimes prayerTimes,
    Map<String, bool> reminderSettings,
  ) async {
    // Cancel all previous notifications
    await cancelAllNotifications();

    final prayers = {
      'Subuh': prayerTimes.fajr,
      'Dzuhur': prayerTimes.dhuhr,
      'Ashar': prayerTimes.asr,
      'Maghrib': prayerTimes.maghrib,
      'Isya': prayerTimes.isha,
    };

    int notificationId = 0;

    for (var entry in prayers.entries) {
      String prayerName = entry.key;
      DateTime prayerTime = entry.value;

      // Cek apakah reminder aktif
      String settingKey = '${prayerName.toLowerCase()}Reminder';
      if (reminderSettings[settingKey] == true) {
        // Notifikasi tepat pada waktu shalat
        await _scheduleNotification(
          notificationId++,
          prayerName,
          prayerTime,
        );

        // Debug: Print jadwal notifikasi
        print('Scheduled $prayerName notification at: $prayerTime');
      }
    }

    // Debug: Tampilkan semua pending notifications
    final pending = await getPendingNotifications();
    print('Total pending notifications: ${pending.length}');
    for (var notif in pending) {
      print('ID: ${notif.id}, Title: ${notif.title}, Body: ${notif.body}');
    }
  }

  Future<void> _scheduleNotification(
    int id,
    String prayerName,
    DateTime scheduledTime,
  ) async {
    // Ambil motivasi random
    final random = Random();
    String motivation = prayerMotivations[random.nextInt(prayerMotivations.length)];
    String dua = prayerDuas[prayerName] ?? '';

    // Pastikan waktu notifikasi di masa depan
    DateTime now = DateTime.now();
    DateTime notificationTime = scheduledTime;
    
    // Jika waktu sudah lewat hari ini, jadwalkan untuk besok
    if (notificationTime.isBefore(now)) {
      notificationTime = notificationTime.add(const Duration(days: 1));
      print('$prayerName time passed today, scheduling for tomorrow: $notificationTime');
    }

    final androidDetails = AndroidNotificationDetails(
      'prayer_channel',
      'Prayer Notifications',
      channelDescription: 'Notifications for prayer times',
      importance: Importance.max,
      priority: Priority.high,
      sound: const RawResourceAndroidNotificationSound('adhan'), // ✅ Suara adhan
      enableVibration: true,
      playSound: true,
      enableLights: true,
      autoCancel: false, // Tidak hilang otomatis
      ongoing: false,
      visibility: NotificationVisibility.public,
      channelShowBadge: true,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true, // Muncul full screen
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: true,
      sound: 'adhan.mp3', // ✅ Suara adhan untuk iOS
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Gunakan exactAllowWhileIdle untuk memastikan muncul tepat waktu
    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      '⏰ Waktu Shalat $prayerName Tiba!',
      '$motivation\n\n$dua',
      tz.TZDateTime.from(notificationTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat setiap hari pada waktu yang sama
    );
  }

  // Schedule notifikasi shalat sunnah
  Future<void> scheduleSunnahNotifications(
    Map<String, bool> sunnahSettings,
    DateTime dhuhaTime,
    DateTime tahajudTime,
    DateTime witirTime,
  ) async {
    int baseId = 100; // Gunakan ID berbeda dari shalat fardhu

    if (sunnahSettings['dhuhaReminder'] == true) {
      await _scheduleNotification(baseId, 'Dhuha', dhuhaTime);
    }

    if (sunnahSettings['tahajudReminder'] == true) {
      await _scheduleNotification(baseId + 1, 'Tahajud', tahajudTime);
    }

    if (sunnahSettings['witirReminder'] == true) {
      await _scheduleNotification(baseId + 2, 'Witir', witirTime);
    }
  }

  // Tampilkan notifikasi langsung (untuk testing)
  Future<void> showImmediateNotification(String prayerName) async {
    print('🔔 Attempting to show immediate notification for $prayerName');
    
    final random = Random();
    String motivation = prayerMotivations[random.nextInt(prayerMotivations.length)];
    String dua = prayerDuas[prayerName] ?? '';

    const androidDetails = AndroidNotificationDetails(
      'prayer_channel',
      'Prayer Notifications',
      channelDescription: 'Notifications for prayer times',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('adhan'), // ✅ Suara adhan
      enableVibration: true,
      playSound: true,
      enableLights: true,
      autoCancel: false,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: true,
      sound: 'adhan.mp3', // ✅ Suara adhan untuk iOS
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _flutterLocalNotificationsPlugin.show(
        999, // ID khusus untuk immediate notification
        '🕌 Waktu Shalat $prayerName',
        '$motivation\n\n$dua',
        details,
      );
      print('✅ Immediate notification sent successfully for $prayerName with adhan sound');
    } catch (e) {
      print('❌ Error showing notification: $e');
    }
  }
  
  // Method untuk test notifikasi sederhana
  Future<void> showTestNotification() async {
    print('🧪 Testing simple notification...');
    
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Test notification channel',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    try {
      await _flutterLocalNotificationsPlugin.show(
        0,
        'Test Notification',
        'If you see this, notifications are working!',
        details,
      );
      print('✅ Test notification sent');
    } catch (e) {
      print('❌ Test notification failed: $e');
    }
  }

  // Cancel semua notifikasi
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  // Cancel notifikasi tertentu
  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  // Cek pending notifications (untuk debug)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }
}