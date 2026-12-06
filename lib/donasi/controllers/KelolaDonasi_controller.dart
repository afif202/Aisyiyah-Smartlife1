import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class KelolaDonasi_controller extends GetxController {
  final supabase = Supabase.instance.client;

  var isLoading = true.obs;
  var donasiList = <Map<String, dynamic>>[].obs;

  String? userWilayahId;
  String? userDaerahId;
  String? userCabangId;
  String? userRantingId;
  String? roleTipe;
  var roleFullAccess = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDonasiByScope();

    // Refresh when online
    ever(Get.find<ConnectivityService>().isConnected, (bool connected) {
      if (connected && donasiList.isEmpty) {
        fetchDonasiByScope();
      }
    });
  }

  Future<void> fetchDonasiByScope() async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) {
        if (donasiList.isEmpty) isLoading.value = false;
        return;
      }

      isLoading.value = true;
      final user = supabase.auth.currentUser;

      if (user == null) {
        isLoading.value = false;
        return;
      }

      // 1. Ambil context profil & role user
      final profileResponse = await supabase
          .from('profiles')
          .select('role:role_id(tipe, full_access), wilayah_id, daerah_id, cabang_id, ranting_id')
          .eq('id', user.id)
          .single()
          .timeout(const Duration(seconds: 2));

      userWilayahId = profileResponse["wilayah_id"]?.toString();
      userDaerahId = profileResponse["daerah_id"]?.toString();
      userCabangId = profileResponse["cabang_id"]?.toString();
      userRantingId = profileResponse["ranting_id"]?.toString();
      
      if (profileResponse["role"] != null) {
        roleTipe = profileResponse["role"]["tipe"]?.toString().toLowerCase();
        roleFullAccess.value = profileResponse["role"]["full_access"] ?? false;
      }

      // 2. Build Query
      // Ambil donasi dan join profiles pembuatnya
      final response = await supabase
          .from('donasi_rk')
          .select('''
            *, 
            profiles(
              nama_depan, nama_belakang, foto_profile,
              wilayah_id, daerah_id, cabang_id, ranting_id,
              wilayah:wilayah_id(nama), 
              daerah:daerah_id(nama), 
              cabang:cabang_id(nama), 
              ranting:ranting_id(nama)
            )
          ''')
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 2));

      final List<Map<String, dynamic>> allData = List<Map<String, dynamic>>.from(response);

      // Filter di Client Side: Tampilkan milik saya ATAU yang masuk dalam scope kepemimpinan saya
      donasiList.assignAll(allData.where((item) {
        // 1. Jika saya pembuatnya
        if (item['profiles_id'] == user.id) return true;

        // 2. Jika item tersebut milik orang lain, tapi di scope yang sama dengan saya
        final p = item['profiles'];
        if (p == null) return false;

        if (userWilayahId != null && p['wilayah_id'] == userWilayahId) return true;
        if (userDaerahId != null && p['daerah_id'] == userDaerahId) return true;
        if (userCabangId != null && p['cabang_id'] == userCabangId) return true;
        if (userRantingId != null && p['ranting_id'] == userRantingId) return true;

        return false;
      }).toList());

    } catch (e) {
      print("Error fetch donasi: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteDonasi(String id, String? imageUrl) async {
    try {
      // Hapus gambar jika ada
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final uri = Uri.parse(imageUrl);
          final pathSegments = uri.pathSegments;
          // Asumsi path storage: bucket/folder/filename
          // Contoh: donasi-gambar/items/namafile.jpg
          if (pathSegments.length >= 2) {
            final bucket = pathSegments[pathSegments.indexOf('public') + 1]; // Menyesuaikan URL Supabase
            final filePath = pathSegments.sublist(pathSegments.indexOf(bucket) + 1).join('/');
            await supabase.storage.from(bucket).remove([filePath]);
          }
        } catch (e) {
          print("Error deleting image from storage: $e");
        }
      }

      await supabase.from('donasi_rk').delete().eq('id', id);
      donasiList.removeWhere((item) => item['id'] == id);
      Get.snackbar("Sukses", "Donasi berhasil dihapus");
    } catch (e) {
      Get.snackbar("Error", "Gagal menghapus donasi: $e");
    }
  }
}
