import 'package:aisyiyah_smartlife/jadwalKegiatan/controllers/jadwal_kegiatan_controller.dart';
import 'package:get/get.dart';

class JadwalKegiatanBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JadwalKegiatanController>(
          () => JadwalKegiatanController(),
    );
  }
}