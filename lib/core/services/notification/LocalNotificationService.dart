import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; // Wajib import GetStorage
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Pastikan import model Kegiatan agar tipe data dikenali
import 'package:aisyiyah_smartlife/jadwalKegiatan/models/KegiatanModel.dart';

class LocalNotificationService {
  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Request Permission Android 13+
    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  Future<bool> checkExactAlarmPermission() async {
    if (Platform.isAndroid) {
      final androidImplementation = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        final bool? granted = await androidImplementation.requestExactAlarmsPermission();
        return granted ?? false;
      }
    }
    return true;
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String sound = 'default',
  }) async {

    // Setup Channel (Pastikan ID channel unik jika beda suara)
    String channelId = 'reminder_channel_default';

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Pengingat Kegiatan',
          channelDescription: 'Channel untuk pengingat kegiatan',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  // --- [PERBAIKAN] LOGIKA SYNC ALARM ---
  Future<void> syncAlarms(List<KegiatanModel> freshEvents) async {
    final box = GetStorage();

    // Pastikan membaca sebagai List, jika null inisialisasi list kosong
    List<dynamic> myAlarms = box.read<List>('my_alarms') ?? [];

    if (myAlarms.isEmpty) return;

    List<dynamic> updatedAlarms = [];
    bool hasChanges = false;

    for (var alarm in myAlarms) {
      if (alarm == null) continue;
      String savedId = alarm['id'].toString();
      String savedDateStr = alarm['eventDate'];

      // [FIX UTAMA] Gunakan key 'alarmId', bukan 'hashCode'
      // Berikan nilai default 0 jika null agar aplikasi tidak crash
      int notifId = (alarm['alarmId'] ?? 0) as int;

      if (notifId == 0) continue;

      // 1. Cari apakah ID kegiatan ini masih ada di data Supabase terbaru?
      final freshEvent = freshEvents.firstWhereOrNull((k) => k.id.toString() == savedId);

      if (freshEvent == null) {
        // KASUS A: Kegiatan sudah DIHAPUS
        await cancelNotification(notifId);
        hasChanges = true;
      }
      else {
        // KASUS B: Kegiatan ADA, cek Tanggal
        if (freshEvent.tanggal.toIso8601String() != savedDateStr) {
          // Tanggal berubah -> Hapus alarm lama
          await cancelNotification(notifId);


          Get.snackbar("Jadwal Berubah",
              "Jadwal '${freshEvent.nama}' berubah tanggal. Pengingat lama dihapus.",
              duration: const Duration(seconds: 5),
              backgroundColor: Colors.orange,
              colorText: Colors.white,
              snackPosition: SnackPosition.TOP
          );

          hasChanges = true;
        } else {
          // KASUS C: Aman, simpan kembali
          updatedAlarms.add(alarm);
        }
      }
    }

    // Simpan kembali list yang sudah bersih
    if (hasChanges) {
      await box.write('my_alarms', updatedAlarms);
    }
  }

}