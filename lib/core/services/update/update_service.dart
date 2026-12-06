import 'package:aisyiyah_smartlife/core/values/AppUpdateUrl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';
import 'package:ota_update/ota_update.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';

class UpdateService {
  static Future<void> checkForUpdate() async {
    try {
      final upgrader = Upgrader(
        storeController: UpgraderStoreController(
          onAndroid: () => UpgraderAppcastStore(
            appcastURL: AppUpdateUrl.appLog,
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
        
        // Ambil URL unduhan langsung dari file XML (Appcast)
        // Pastikan XML di GitHub mengarah langsung ke file .apk
        String? downloadUrl = upgrader.currentAppStoreListingURL;

        final context = Get.context;
        if (context != null && context.mounted) {
          _showUpdateDialog(context, version, notes, downloadUrl);
        }
      } else {
        debugPrint("Aplikasi sudah versi terbaru.");
      }
    } catch (e) {
      debugPrint("Gagal mengecek update: $e");
    }
  }

  static void _showUpdateDialog(
      BuildContext context, String version, String notes, String? downloadUrl) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text("Update Tersedia v$version"),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Apa yang baru:",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(notes.trim()),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Nanti", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                if (downloadUrl != null) {
                  _executeOtaUpdate(downloadUrl);
                } else {
                  Get.snackbar("Error", "Link unduhan tidak ditemukan");
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text("Update Sekarang"),
            )
          ],
        );
      },
    );
  }

  static void _executeOtaUpdate(String url) async {
    try {
      if (await Permission.requestInstallPackages.request().isGranted) {
        final progress = 0.0.obs;
        final percent = "0".obs;
        final downloadedSize = "0.0".obs;
        final totalSizeStr = "0.0".obs;

        // Ambil ukuran total file APK untuk menghitung MB
        double totalMb = 0;
        try {
          final response = await Dio().head(url);
          final bytes = int.tryParse(response.headers.value('content-length') ?? '0') ?? 0;
          totalMb = bytes / (1024 * 1024);
          totalSizeStr.value = totalMb.toStringAsFixed(1);
        } catch (e) {
          debugPrint("Gagal mendapatkan ukuran file: $e");
        }

        Get.dialog(
          PopScope(
            canPop: false,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: const Text("Mengunduh Pembaruan"),
              content: Obx(() => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Sedang mengunduh file APK, mohon jangan tutup aplikasi."),
                      const SizedBox(height: 20),
                      LinearProgressIndicator(
                        value: progress.value,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(Get.theme.primaryColor),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${percent.value}%",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (totalMb > 0)
                            Text(
                              "${downloadedSize.value} MB / ${totalSizeStr.value} MB",
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                        ],
                      ),
                    ],
                  )),
            ),
          ),
          barrierDismissible: false,
        );

        OtaUpdate().execute(
          url,
          destinationFilename: 'aisyiyah_smartlife_update.apk',
          androidProviderAuthority: 'com.example.aisyiyah_smartlife.ota_update_provider',
          usePackageInstaller: true,
        ).listen(
          (OtaEvent event) {
            switch (event.status) {
              case OtaStatus.DOWNLOADING:
                percent.value = event.value ?? "0";
                double p = (double.tryParse(event.value ?? "0") ?? 0);
                progress.value = p / 100;
                if (totalMb > 0) {
                  downloadedSize.value = (totalMb * (p / 100)).toStringAsFixed(1);
                }
                break;
              case OtaStatus.INSTALLING:
                if (Get.isDialogOpen == true) Get.back();
                debugPrint('Memasang...');
                break;
              case OtaStatus.INSTALLATION_DONE:
                debugPrint('Instalasi selesai');
                break;
              case OtaStatus.PERMISSION_NOT_GRANTED_ERROR:
                if (Get.isDialogOpen == true) Get.back();
                Get.snackbar("Izin Ditolak", "Aplikasi tidak memiliki izin untuk menginstal.");
                break;
              case OtaStatus.DOWNLOAD_ERROR:
                if (Get.isDialogOpen == true) Get.back();
                Get.snackbar("Gagal Unduh", "Terjadi kesalahan saat mengunduh APK.");
                break;
              case OtaStatus.CHECKSUM_ERROR:
                if (Get.isDialogOpen == true) Get.back();
                Get.snackbar("Error Checksum", "File APK tidak valid atau korup.");
                break;
              case OtaStatus.INTERNAL_ERROR:
                if (Get.isDialogOpen == true) Get.back();
                Get.snackbar("Error Internal", "Terjadi kesalahan sistem saat update.");
                break;
              default:
                debugPrint('OTA Status: ${event.status}');
                break;
            }
          },
        );
      } else {
        Get.snackbar("Izin Ditolak", "Aplikasi butuh izin untuk menginstal pembaruan.");
        await openAppSettings();
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      debugPrint('Gagal menjalankan OTA Update: $e');
      Get.snackbar("Error", "Gagal memperbarui aplikasi.");
    }
  }
}
