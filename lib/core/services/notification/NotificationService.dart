import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  final supabase = Supabase.instance.client;
  final _firebaseMessaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // 1. Inisialisasi & Request Permission
  Future<void> initNotifications() async {
    await _setupAndroidChannel();
    await _requestStandardPermissions();

    // Request permission untuk iOS/Android 13+
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');

      final fcmToken = await _firebaseMessaging.getToken();
      if (fcmToken != null) {
        await _saveTokenToDatabase(fcmToken);
      }
      // Listener jika token berubah (refresh)
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        _saveTokenToDatabase(newToken);
      });
    } else {
      print('User declined');
    }
  }

  // 2. Simpan Token ke Tabel Profiles Supabase
  Future<void> _saveTokenToDatabase(String token) async {
    final user = supabase.auth.currentUser;

    if (user != null) {
      try {
        await supabase.from('profiles').update({
          'fcm_token': token, // Pastikan kolom ini sudah dibuat di DB
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', user.id);

        subscribeToHierarchicalTopics();
      } catch (e) {
        print("Notif,59");
      }
    }
  }

// [FITUR BARU] 3. Subscribe ke Topik Berdasarkan Profil User
  // Ini kunci agar notifikasi jadwal otomatis sampai ke orang yang tepat
  //panggil fungsi kalo pengguna login
  Future<void> subscribeToHierarchicalTopics() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      // 1. Ambil data profil DAN lakukan Deep Join untuk mencari induk hirarki
      // Kita ambil data dari tabel profil, tapi juga minta data dari tabel ranting->cabang->daerah
      final response = await supabase
          .from('profiles')
          .select('''
            wilayah_id, 
            daerah_id, 
            cabang_id, 
            ranting_id,
            ranting:ranting_id (
              cabang_id,
              cabang:cabang_id (
                daerah_id,
                daerah:daerah_id (
                   wilayah_id
                )
              )
            )
          ''')
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        // Variabel penampung ID
        String? wId = response['wilayah_id']?.toString();
        String? dId = response['daerah_id']?.toString();
        String? cId = response['cabang_id']?.toString();
        String? rId = response['ranting_id']?.toString();

        // --- LOGIKA AUTO-DETECT HIERARKI ---
        // Jika data di profile kosong, ambil dari hasil Join Ranting
        if (response['ranting'] != null) {
          final dataRanting = response['ranting'];

          // Isi Cabang ID jika kosong
          if (cId == null && dataRanting['cabang_id'] != null) {
            cId = dataRanting['cabang_id'].toString();
          }

          // Isi Daerah ID jika kosong (ambil dari dalam objek cabang)
          if (dId == null && dataRanting['cabang'] != null) {
            final dataCabang = dataRanting['cabang'];
            if (dataCabang['daerah_id'] != null) {
              dId = dataCabang['daerah_id'].toString();
            }

            // Isi Wilayah ID jika kosong
            if (wId == null && dataCabang['daerah'] != null) {
              if (dataCabang['daerah']['wilayah_id'] != null) {
                wId = dataCabang['daerah']['wilayah_id'].toString();
              }
            }
          }
        }
        // ------------------------------------

        // SEKARANG LAKUKAN SUBSCRIBE
        // Pastikan subscribe ke SEMUA level yang ditemukan

        // 1. Level Wilayah
        if (wId != null) {
          await _firebaseMessaging.subscribeToTopic("wilayah_$wId");
          print("Subscribed to Topic: wilayah_$wId");
        }

        // 2. Level Daerah
        if (dId != null) {
          await _firebaseMessaging.subscribeToTopic("daerah_$dId");
          print("Subscribed to Topic: daerah_$dId");
        }

        // 3. Level Cabang
        if (cId != null) {
          await _firebaseMessaging.subscribeToTopic("cabang_$cId");
          print("Subscribed to Topic: cabang_$cId");
        }

        // 4. Level Ranting
        if (rId != null) {
          await _firebaseMessaging.subscribeToTopic("ranting_$rId");
          print("Subscribed to Topic: ranting_$rId");
        }
      }
    } catch (e) {
      print("Gagal melakukan subscribe topic:");
    }
  }

  // 4. Unsubscribe All (Opsional: Dipanggil saat Logout)
  Future<void> unsubscribeFromAllTopics() async {

    await _firebaseMessaging.deleteToken();
    print("FCM Token deleted (Unsubscribed from all)");
  }

  // 5. Setup Handler untuk Notifikasi saat App dibuka (Foreground)
  void setupForegroundHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');

      if (message.notification != null) {
        // Tampilkan Snackbar Kustom
        Get.snackbar(
            message.notification!.title ?? "Notifikasi",
            message.notification!.body ?? "Ada pembaruan data",
            backgroundColor: Get.theme.primaryColor.withOpacity(0.9),
            colorText: Get.theme.canvasColor,
            icon: Icon(Icons.notifications_active, color: Colors.white),
            duration: const Duration(seconds: 4),
            onTap: (_) {
              if (message.data.isNotEmpty) {
                handleNotificationClick(message.data);
              }
            }
        );
      }
    });
  }

  void handleNotificationClick(Map<String, dynamic> data) {


    if (data.containsKey('kegiatan_id')) {
      final String id = data['kegiatan_id'].toString();

      print("Mengarahkan ke Detail Kegiatan ID: $id");

      // Pastikan route '/detail-kegiatan' sudah terdaftar di GetPages
      Get.toNamed('/detail-kegiatan', arguments: id);

      Get.snackbar("Info", "Membuka Detail Kegiatan",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    } else {
      print("Error: Key 'kegiatan_id' tidak ditemukan di dalam payload data");
    }
  }

  Future<void> checkTerminatedNotification() async {
    try {

      RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();

      if (initialMessage != null && initialMessage.data.isNotEmpty) {
        print("TERMINATED NOTIF DETECTED: ${initialMessage.data}");

        await Future.delayed(const Duration(milliseconds: 2500));

        //NotificationService().handleMessageNavigation(initialMessage.data);
        handleNotificationClick(initialMessage.data);

      }
    } catch (e) {
      print("Error checking terminated notification: $e");
    }
  }

  // [FUNGSI BARU 15/01/26] Membuat Channel High Priority
  Future<void> _setupAndroidChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // ID ini HARUS sama dengan di index.ts Supabase
      'Notifikasi Penting', // Nama yang muncul di setting HP user
      description: 'Saluran ini digunakan untuk notifikasi jadwal penting.',
      importance: Importance.max, // MAX = Muncul pop-up & suara keras
      playSound: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }
  Future<void> _requestStandardPermissions() async {
    // Langkah A: Request via Firebase (Ini memunculkan dialog native dasar)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Langkah B: Cek apakah user menolak atau HP butuh setting manual
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Izin diberikan.');
    } else if (settings.authorizationStatus == AuthorizationStatus.denied ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      await _showPermissionDialog();
    }
  }

  // Fungsi untuk menampilkan Dialog Edukasi ketika izin ditolak
  Future<void> _showPermissionDialog() async {
    await Get.defaultDialog(
      title: "Izin Notifikasi Diperlukan",
      titleStyle: TextStyle(fontWeight: FontWeight.bold),
      content: Column(
        children: [
          Icon(Icons.notification_important, size: 50, color: Colors.orange),
          SizedBox(height: 10),
          Text(
            "Agar Anda tidak ketinggalan jadwal kegiatan Aisyiyah, mohon izinkan notifikasi.",
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          // Pesan khusus untuk HP China (Xiaomi/Oppo/Vivo)
          if (Platform.isAndroid)
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8)
              ),
              child: Text(
                "PENTING: \nPastikan 'Tampil di Layar Kunci' (Show on Lock Screen) dan 'Suara' diaktifkan di pengaturan.",
                style: TextStyle(fontSize: 12, color: Colors.red[800]),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
      textConfirm: "Buka Pengaturan",
      textCancel: "Nanti Saja",
      confirmTextColor: Colors.white,
      onConfirm: () {
        // Tutup dialog dulu
        Get.back();
        // Buka halaman pengaturan notifikasi aplikasi secara spesifik
        AppSettings.openAppSettings(type: AppSettingsType.notification);
      },
      onCancel: () => print("User menolak buka setting"),
    );
  }


}