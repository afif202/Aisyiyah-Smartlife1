import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:aisyiyah_smartlife/core/services/notification/NotificationService.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class Profile_controller extends GetxController {
  final SupabaseClient supabase;
  final NotificationService notificationService;
  final Box _cacheBox;

  Profile_controller({
    SupabaseClient? supabaseClient,
    NotificationService? notificationService,
    Box? cacheBox,
  })  : supabase = supabaseClient ?? Supabase.instance.client,
        notificationService = notificationService ?? NotificationService(),
        _cacheBox = cacheBox ?? Hive.box('profile_cache');

  var isLoading = false.obs;
  var statsList = <Map<String, dynamic>>[].obs;

  // Variabel ID Lokasi User
  String? userWilayahId;
  String? userDaerahId;
  String? userCabangId;
  String? userRantingId;

  // Observable Lists untuk UI
  var layananWilayahList = <Map<String, dynamic>>[].obs;
  var layananDaerahList = <Map<String, dynamic>>[].obs;
  var layananCabangList = <Map<String, dynamic>>[].obs;
  var layananRantingList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadCachedData();
    // Panggil stats dashboard
    fetchDashboardStats();

    // Panggil data user dulu -> baru panggil layanan
    fetchUserContext();

    // Refresh when online
    ever(Get.find<ConnectivityService>().isConnected, (bool connected) {
      if (connected && statsList.isEmpty) {
        fetchDashboardStats();
        fetchUserContext();
      }
    });
  }

  void loadCachedData() {
    final cachedStats = _cacheBox.get('dashboard_stats');
    if (cachedStats != null && cachedStats is List) {
      statsList.assignAll(
        cachedStats.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
    }

    final cachedLayanan = _cacheBox.get('layanan_data');
    if (cachedLayanan != null && cachedLayanan is Map) {
      final data = Map<String, dynamic>.from(cachedLayanan);
      layananWilayahList.assignAll(
        (data['wilayah'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
      layananDaerahList.assignAll(
        (data['daerah'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
      layananCabangList.assignAll(
        (data['cabang'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
      layananRantingList.assignAll(
        (data['ranting'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
    }

    final cachedContext = _cacheBox.get('user_context');
    if (cachedContext != null && cachedContext is Map) {
      final ctx = Map<String, dynamic>.from(cachedContext);
      userWilayahId = ctx['wilayah_id'];
      userDaerahId = ctx['daerah_id'];
      userCabangId = ctx['cabang_id'];
      userRantingId = ctx['ranting_id'];
    }
  }

  /// 1. AMBIL DATA PROFIL USER TERLEBIH DAHULU
  /// Fungsi ini penting untuk mengisi userWilayahId, userDaerahId, dll
  /// sebelum melakukan query ke tabel layanan.
  Future<void> fetchUserContext() async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('profiles')
          .select('wilayah_id, daerah_id, cabang_id, ranting_id')
          .eq('id', user.id)
          .single()
          .timeout(const Duration(seconds: 2));

      if (response != null) {
        userWilayahId = response['wilayah_id']?.toString();
        userDaerahId = response['daerah_id']?.toString();
        userCabangId = response['cabang_id']?.toString();
        userRantingId = response['ranting_id']?.toString();

        await _cacheBox.put('user_context', {
          'wilayah_id': userWilayahId,
          'daerah_id': userDaerahId,
          'cabang_id': userCabangId,
          'ranting_id': userRantingId,
        });

        // Setelah ID didapatkan, baru ambil data layanan
        fetchLayananData();
      }
    } catch (e) {
      print("Error fetching user context: $e");
    }
  }

  Future<void> fetchDashboardStats() async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase.rpc(
          'get_dashboard_stats',
          params: {'request_user_id': user.id}
      ).timeout(const Duration(seconds: 2));

      if (response != null) {
        List<dynamic> data = response;
        final list = data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        statsList.assignAll(list);
        await _cacheBox.put('dashboard_stats', list);
      }
    } catch (e) {
      print("Error fetching stats via RPC: $e");
    }
  }

  Future<void> fetchLayananData() async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      List<String> conditions = [];

      // Debugging IDs
      print("Fetching Layanan for IDs -> W:$userWilayahId, D:$userDaerahId, C:$userCabangId, R:$userRantingId");

      // 1. Layanan Ranting: Cocokkan ID Ranting
      if (userRantingId != null) {
        conditions.add('ranting_id.eq.$userRantingId');
      }

      // 2. Layanan Cabang: Cocokkan ID Cabang DAN Pastikan bukan milik ranting manapun (ranting_id is null)
      if (userCabangId != null) {
        conditions.add('and(cabang_id.eq.$userCabangId,ranting_id.is.null)');
      }

      // 3. Layanan Daerah: Cocokkan ID Daerah DAN Pastikan bukan milik cabang manapun
      if (userDaerahId != null) {
        conditions.add('and(daerah_id.eq.$userDaerahId,cabang_id.is.null)');
      }

      // 4. Layanan Wilayah: Cocokkan ID Wilayah DAN Pastikan bukan milik daerah manapun
      if (userWilayahId != null) {
        conditions.add('and(wilayah_id.eq.$userWilayahId,daerah_id.is.null)');
      }

      if (conditions.isEmpty) {
        print("Warning: User tidak memiliki ID wilayah/daerah/cabang/ranting.");
        return;
      }

      // Eksekusi Query dengan Filter Ketat
      final response = await supabase
          .from('layanan')
          .select()
          .or(conditions.join(','))
          .timeout(const Duration(seconds: 2));

      final List<dynamic> data = response as List<dynamic>;

      layananWilayahList.clear();
      layananDaerahList.clear();
      layananCabangList.clear();
      layananRantingList.clear();

      // Grouping Data ke List masing-masing dengan casting yang aman
      for (var rawItem in data) {
        final item = Map<String, dynamic>.from(rawItem as Map);
        if (item['ranting_id'] != null) {
          layananRantingList.add(item);
        } else if (item['cabang_id'] != null) {
          layananCabangList.add(item);
        } else if (item['daerah_id'] != null) {
          layananDaerahList.add(item);
        } else if (item['wilayah_id'] != null) {
          layananWilayahList.add(item);
        }
      }

      await _cacheBox.put('layanan_data', {
        'wilayah': layananWilayahList.toList(),
        'daerah': layananDaerahList.toList(),
        'cabang': layananCabangList.toList(),
        'ranting': layananRantingList.toList(),
      });
    } catch (e) {
      print("Error fetching layanan: $e");
    }
  }

  Future<void> handleLogout() async {
    isLoading.value = true;
    final prefs = await SharedPreferences.getInstance();

    try {
      Get.find<AnalyticsService>().logLogout();
      await notificationService.unsubscribeFromAllTopics();
      await supabase.auth.signOut();

      await prefs.clear();
      Get.offAllNamed(Routes.LOGIN);
      Get.snackbar('Berhasil', 'Anda telah logout', backgroundColor: AppColors.green_1, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal logout: $e', backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}