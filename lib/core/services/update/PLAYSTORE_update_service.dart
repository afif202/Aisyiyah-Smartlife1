/*
import 'package:aisyiyah_smartlife/core/values/AppUpdateUrl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

class UpdateService {
  static Future<void> checkForUpdate() async {
    try {
      final upgrader = Upgrader(
        storeController: UpgraderStoreController(
          onAndroid: () => UpgraderAppcastStore(
            appcastURL: AppUpdateUrl.appLog,
            // 2. PERBAIKAN DI SINI:
            // Masukkan Version object, bukan UpgraderOS
            osVersion: Version.parse('1.0.0'),
          ),
          oniOS: () => UpgraderAppcastStore(
            appcastURL: AppUpdateUrl.appLog,
            osVersion: Version.parse('1.0.0'),
          ),
        ),
        languageCode: 'id',
        minAppVersion: '1.0.0',
        debugLogging: true,
      );

      await upgrader.initialize();

      if (upgrader.isUpdateAvailable()) {
        String version = upgrader.currentAppStoreVersion ?? "Terbaru";
        String notes = upgrader.releaseNotes ?? "Fitur baru tersedia.";

        final context = Get.context;
        if (context != null && context.mounted) {
          _showUpdateDialog(context, version, notes, upgrader);
        }
      } else {
        print("Aplikasi sudah versi terbaru.");
      }

    } catch (e) {
      print("Gagal mengecek update: $e");
    }
  }

  static void _showUpdateDialog(BuildContext context, String version, String notes, Upgrader upgrader) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text("Update Tersedia v$version"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Fitur Baru:", style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text(notes),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Nanti"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                upgrader.sendUserToAppStore();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 18,
                ),
              ),
              child: const Text("Update Sekarang"),
            )
          ],
        );
      },
    );
  }
}

 */