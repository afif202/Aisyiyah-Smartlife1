import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:math';
import 'package:hive/hive.dart';
import 'package:get_storage/get_storage.dart';
import 'package:aisyiyah_smartlife/my_quran/models/JadwalSholat/JadwalSholat_model.dart';

class JadwalSholat_notification {
  static final JadwalSholat_notification _instance = JadwalSholat_notification._internal();
  factory JadwalSholat_notification() => _instance;
  JadwalSholat_notification._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Init Timezone
    tz.initializeTimeZones();
    // Set lokasi ke default (bisa disesuaikan dengan lokasi user nanti)
    tz.setLocalLocation(tz.local);

    // 2. Init Android Settings
    // Pastikan ada icon 'app_icon' di android/app/src/main/res/drawable
    // Jika tidak ada, gunakan '@mipmap/ic_launcher'
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. Init iOS Settings
    const DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload == 'reschedule_prayer') {
          // Logika pemicu jadwal ulang di sini
          print("Notifikasi Adzan Selesai/Diklik: Memicu jadwal ulang...");
          _triggerReschedule();
        }
      },
    );
  }

  /// Fungsi internal untuk memicu penjadwalan ulang dari data LOKAL
  Future<void> _triggerReschedule() async {
    try {
      final box = GetStorage();
      final hiveBox = await Hive.openBox('jadwal_sholat_cache');
      
      // 1. Ambil Status Alarm dari GetStorage (Mana yang ON)
      Map<String, dynamic> alarmStates = box.read('sholat_alarm_states') ?? {};
      
      // 2. Ambil Data Jadwal dari Hive
      final dynamic rawData = hiveBox.get('last_schedule_data');
      if (rawData == null) return;

      final address = hiveBox.get('last_address', defaultValue: "");
      final lat = hiveBox.get('last_lat', defaultValue: 0.0);
      final long = hiveBox.get('last_long', defaultValue: 0.0);

      final model = JadwalSholat_model.fromAladhan(
          Map<String, dynamic>.from(rawData), address, lat, long
      );

      // 3. Daftar Lengkap Waktu (Sesuai dengan model dan UI)
      Map<String, String> allPrayerTimes = {
        'Imsak': model.imsak,
        'Subuh': model.subuh,
        'Terbit': model.terbit,
        'Dzuhur': model.dzuhur,
        'Ashar': model.ashar,
        'Maghrib': model.maghrib,
        'Isya': model.isya,
        'Tengah Malam': model.midnight,
        'Sepertiga Malam Awal': model.firstThird,
        'Sepertiga Malam Akhir': model.lastThird,
      };

      DateTime now = DateTime.now();

      // 4. Looping untuk menjadwalkan
      allPrayerTimes.forEach((name, timeStr) {
        // CEK 1: Apakah user mengaktifkan alarm untuk waktu ini?
        bool isEnabled = alarmStates[name] ?? false;
        
        if (isEnabled) {
          DateTime scheduledDate = _parseTimeStr(timeStr);

          // CEK 2: Apakah waktunya masih di masa depan?
          if (scheduledDate.isAfter(now)) {
            scheduleAdzan(
              "Waktu $name", 
              name.toLowerCase().contains("malam") 
                ? "Mari bangun untuk menunaikan ibadah $name"
                : "Mari segerakan menunaikan ibadah $name", 
              scheduledDate
            );
          }
        }
      });

      print("Reschedule otomatis selesai berdasarkan preferensi user.");

    } catch (e) {
      print("Error _triggerReschedule: $e");
    }
  }

  /// Helper untuk merubah string waktu (HH:mm WIB) ke DateTime hari ini
  DateTime _parseTimeStr(String timeStr) {
    // Ambil bagian jam saja, misal "04:30 WIB" -> "04:30"
    String cleanTime = timeStr.split(' ')[0];
    List<String> parts = cleanTime.split(':');
    int hour = int.parse(parts[0]);
    int minute = int.parse(parts[1]);

    DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  Future<void> requestPermissions() async {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Menjadwalkan Notifikasi dengan ID Unik <random>0510
  Future<void> scheduleAdzan(String title, String body, DateTime scheduledTime) async {
    try {
      // Membuat ID Unik dengan pola <random_3_digit>0510
      // Gunakan Random().nextInt(900) + 100 untuk mendapatkan 3 digit acak (100-999)
      final int randomPart = Random().nextInt(900) + 100;
      final int uniqueId = int.parse("${randomPart}0510");

      // Konversi DateTime ke TZDateTime
      final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

      // Jika waktu sudah lewat hari ini, jangan jadwalkan
      if (tzScheduledTime.isBefore(tz.TZDateTime.now(tz.local))) {
        return;
      }

      await flutterLocalNotificationsPlugin.zonedSchedule(
        uniqueId,
        title,
        body,
        tzScheduledTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'adzan_channel', // Id Channel
            'Jadwal Adzan', // Nama Channel
            channelDescription: 'Notifikasi untuk waktu sholat',
            importance: Importance.max,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound('adzan'), // Pastikan file ada di res/raw
            playSound: true,

            // --- PERBAIKAN UTAMA ---
            // Mengubah tipe notifikasi menjadi 'Alarm'.
            // Ini membuat suara tidak berhenti meski panel notifikasi dibuka/digeser.
            category: AndroidNotificationCategory.alarm,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            visibility: NotificationVisibility.public,
            fullScreenIntent: true, // Tambahan: Agar muncul di lockscreen saat alarm bunyi
          ),
          iOS: DarwinNotificationDetails(
            sound: 'adzan.aiff',
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'reschedule_prayer', // Payload untuk menandai aksi setelah notifikasi
      );

      print("Berhasil menjadwalkan $title dengan ID: $uniqueId");

    } catch (e) {
      print("Error scheduleAdzan: $e");
    }
  }

  /// Menampilkan Notifikasi Hitung Mundur (Ongoing di Status Bar)
  Future<void> showCountdownNotification(String prayerName, DateTime targetTime) async {
    try {
      const int notificationId = 9990510; // ID unik untuk ongoing timer

      final AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'countdown_timer_channel',
        'Timer Jadwal Sholat',
        channelDescription: 'Menampilkan hitung mundur waktu sholat di bilah notifikasi',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true, // Notifikasi tidak bisa di-swipe (Ongoing)
        onlyAlertOnce: true,
        showWhen: true,
        usesChronometer: true, // Menggunakan fitur jam sistem
        chronometerCountDown: true, // Mode Hitung Mundur
        when: targetTime.millisecondsSinceEpoch, // Set langsung di sini
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.status,
      );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
      );

      await flutterLocalNotificationsPlugin.show(
        notificationId,
        'Menuju Waktu $prayerName',
        'Segera bersiap menunaikan ibadah sholat.',
        platformChannelSpecifics,
      );
    } catch (e) {
      print("Error showCountdownNotification: $e");
    }
  }

  /// Menghapus Notifikasi Hitung Mundur
  Future<void> cancelCountdownNotification() async {
    await flutterLocalNotificationsPlugin.cancel(9990510);
  }

  /// Menampilkan Notifikasi Sederhana (Untuk suara timer habis)
  Future<void> showSimpleNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'simple_notification_channel',
      'Notifikasi Sederhana',
      channelDescription: 'Notifikasi untuk info umum',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  /// Membatalkan semua notifikasi
  Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}