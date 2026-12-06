import 'package:aisyiyah_smartlife/core/services/notification/NotificationService.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:aisyiyah_smartlife/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

abstract class IProfileRepository {
  Future<Map<String, dynamic>?> fetchUserContext(String userId);
  Future<List<dynamic>?> fetchDashboardStats(String userId);
  Future<List<dynamic>> fetchLayananData(String orCondition);
  Future<void> signOut();
}

abstract class IProfileUIHandler {
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText});
  void navigateToLogin();
}

class ProfileRepositoryImpl implements IProfileRepository {
  final SupabaseClient supabase;
  ProfileRepositoryImpl(this.supabase);

  @override
  Future<Map<String, dynamic>?> fetchUserContext(String userId) async {
    return await supabase
        .from('profiles')
        .select('wilayah_id, daerah_id, cabang_id, ranting_id')
        .eq('id', userId)
        .single();
  }

  @override
  Future<List<dynamic>?> fetchDashboardStats(String userId) async {
    return await supabase.rpc(
        'get_dashboard_stats',
        params: {'request_user_id': userId}
    );
  }

  @override
  Future<List<dynamic>> fetchLayananData(String orCondition) async {
    final response = await supabase
        .from('layanan')
        .select()
        .or(orCondition);
    return response as List<dynamic>;
  }

  @override
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }
}

class ProfileUIHandlerImpl implements IProfileUIHandler {
  @override
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText}) {
    Get.snackbar(title, message, backgroundColor: backgroundColor, colorText: colorText);
  }

  @override
  void navigateToLogin() {
    Get.offAllNamed(Routes.LOGIN);
  }
}

class TestProfileController extends GetxController {
  final IProfileRepository repository;
  final IProfileUIHandler uiHandler;
  final NotificationService notificationService;
  final SupabaseClient supabase;

  TestProfileController({
    required this.repository,
    required this.uiHandler,
    required this.notificationService,
    required this.supabase,
  });

  var isLoading = false.obs;
  var statsList = <Map<String, dynamic>>[].obs;

  String? userWilayahId;
  String? userDaerahId;
  String? userCabangId;
  String? userRantingId;

  var layananWilayahList = <Map<String, dynamic>>[].obs;
  var layananDaerahList = <Map<String, dynamic>>[].obs;
  var layananCabangList = <Map<String, dynamic>>[].obs;
  var layananRantingList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardStats();
    fetchUserContext();
  }

  Future<void> fetchUserContext() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await repository.fetchUserContext(user.id);

      if (response != null) {
        userWilayahId = response['wilayah_id']?.toString();
        userDaerahId = response['daerah_id']?.toString();
        userCabangId = response['cabang_id']?.toString();
        userRantingId = response['ranting_id']?.toString();

        fetchLayananData();
      }
    } catch (e) {
      debugPrint("Error fetching user context: $e");
    }
  }

  Future<void> fetchDashboardStats() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await repository.fetchDashboardStats(user.id);

      if (response != null) {
        List<dynamic> data = response;
        statsList.assignAll(data.map((e) => e as Map<String, dynamic>).toList());
      }
    } catch (e) {
      debugPrint("Error fetching stats via RPC: $e");
    }
  }

  Future<void> fetchLayananData() async {
    try {
      layananWilayahList.clear();
      layananDaerahList.clear();
      layananCabangList.clear();
      layananRantingList.clear();

      List<String> conditions = [];

      if (userRantingId != null) {
        conditions.add('ranting_id.eq.$userRantingId');
      }
      if (userCabangId != null) {
        conditions.add('and(cabang_id.eq.$userCabangId,ranting_id.is.null)');
      }
      if (userDaerahId != null) {
        conditions.add('and(daerah_id.eq.$userDaerahId,cabang_id.is.null)');
      }
      if (userWilayahId != null) {
        conditions.add('and(wilayah_id.eq.$userWilayahId,daerah_id.is.null)');
      }

      if (conditions.isEmpty) return;

      final data = await repository.fetchLayananData(conditions.join(','));

      for (var item in data) {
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
    } catch (e) {
      debugPrint("Error fetching layanan: $e");
    }
  }

  Future<void> handleLogout() async {
    isLoading.value = true;
    try {
      await notificationService.unsubscribeFromAllTopics();
      await repository.signOut();

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      uiHandler.navigateToLogin();
      uiHandler.showSnackbar('Berhasil', 'Anda telah logout', backgroundColor: AppColors.green_1, colorText: Colors.white);
    } catch (e) {
      uiHandler.showSnackbar('Error', 'Gagal logout: $e', backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
