import 'package:aisyiyah_smartlife/donasi/views/XenditWebView_view.dart';
import 'package:aisyiyah_smartlife/donasi/views/components/DonasiNominalDialog_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Abstracting Supabase and UI for Testability
abstract class DonasiRepository {
  Future<List<Map<String, dynamic>>> fetchRegions(String table);
  Future<Map<String, dynamic>?> checkPimpinanStatus(String userId);
  Future<List<Map<String, dynamic>>> fetchDonasi();
  Future<FunctionResponse> invokeXenditPayment(String donasiId, double amount, String donasiNama);
  User? get currentUser;
}

abstract class DonasiUiHandler {
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText});
  void showLoading();
  void hideLoading();
  void showNominalDialog(String namaDonasi, Function(double) onSubmitted);
  void navigateToWebView(String url);
}

class SupabaseDonasiRepository implements DonasiRepository {
  final _supabase = Supabase.instance.client;

  @override
  User? get currentUser => _supabase.auth.currentUser;

  @override
  Future<List<Map<String, dynamic>>> fetchRegions(String table) async {
    final res = await _supabase.from(table).select('nama');
    return List<Map<String, dynamic>>.from(res);
  }

  @override
  Future<Map<String, dynamic>?> checkPimpinanStatus(String userId) async {
    return await _supabase
        .from('profiles')
        .select('role:role_id (tipe)')
        .eq('id', userId)
        .maybeSingle();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchDonasi() async {
    final response = await _supabase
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
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<FunctionResponse> invokeXenditPayment(String donasiId, double amount, String donasiNama) async {
    return await _supabase.functions.invoke(
      'xendit-payment',
      body: {
        'donasi_id': donasiId,
        'input_amount': amount,
        'description': "Donasi: $donasiNama",
      },
    );
  }
}

class GetxDonasiUiHandler implements DonasiUiHandler {
  @override
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText}) {
    Get.snackbar(title, message, backgroundColor: backgroundColor, colorText: colorText);
  }

  @override
  void showLoading() {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
  }

  @override
  void hideLoading() {
    if (Get.isDialogOpen ?? false) Get.back();
  }

  @override
  void showNominalDialog(String namaDonasi, Function(double) onSubmitted) {
    Get.dialog(
      DonasiNominalDialog_view(
        namaDonasi: namaDonasi,
        onNominalSubmitted: onSubmitted,
      ),
    );
  }

  @override
  void navigateToWebView(String url) {
    Get.to(() => XenditWebView_view(url: url));
  }
}

class TestDonasiController extends GetxController {
  final DonasiRepository repository;
  final DonasiUiHandler uiHandler;

  TestDonasiController({DonasiRepository? repository, DonasiUiHandler? uiHandler})
      : repository = repository ?? SupabaseDonasiRepository(),
        uiHandler = uiHandler ?? GetxDonasiUiHandler();

  // State Data
  var donasiList = <Map<String, dynamic>>[].obs; 
  var searchResults = <Map<String, dynamic>>[].obs; 
  var loading = true.obs;

  // Filter & Search State
  var searchQuery = ''.obs;
  var selectedWilayah = RxnString();
  var selectedDaerah = RxnString();
  var selectedCabang = RxnString();
  var selectedRanting = RxnString();

  final searchController = TextEditingController();

  var isPimpinan = false.obs;

  bool get hasActiveFilter =>
      searchQuery.isNotEmpty ||
          selectedWilayah.value != null ||
          selectedDaerah.value != null ||
          selectedCabang.value != null ||
          selectedRanting.value != null;

  var availableWilayah = <String>[].obs;
  var availableDaerah = <String>[].obs;
  var availableCabang = <String>[].obs;
  var availableRanting = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDonasi();
    fetchRegions();
    checkPimpinanStatus();
  }

  Future<void> fetchRegions() async {
    try {
      final resWil = await repository.fetchRegions('wilayah');
      availableWilayah.assignAll(List<String>.from(resWil.map((e) => e['nama'])));

      final resDae = await repository.fetchRegions('daerah');
      availableDaerah.assignAll(List<String>.from(resDae.map((e) => e['nama'])));

      final resCab = await repository.fetchRegions('cabang');
      availableCabang.assignAll(List<String>.from(resCab.map((e) => e['nama'])));

      final resRan = await repository.fetchRegions('ranting');
      availableRanting.assignAll(List<String>.from(resRan.map((e) => e['nama'])));
    } catch (e) {
      print("Error fetching regions: $e");
    }
  }

  Future<void> checkPimpinanStatus() async {
    try {
      final user = repository.currentUser;
      if (user == null) return;

      final response = await repository.checkPimpinanStatus(user.id);

      if (response != null && response['role'] != null) {
        String tipeRole = response['role']['tipe'].toString().toLowerCase();
        
        if (tipeRole.contains('wilayah') || 
            tipeRole.contains('daerah') || 
            tipeRole.contains('cabang') || 
            tipeRole.contains('ranting') ||
            tipeRole.contains('admin')) {
          isPimpinan.value = true;
        }
      }
    } catch (e) {
      print("Error checking pimpinan status: $e");
    }
  }

  Future<void> fetchDonasi() async {
    try {
      loading.value = true;
      final data = await repository.fetchDonasi();
      donasiList.assignAll(data);
      updateFiltersAndSearch(); 
    } catch (e) {
      uiHandler.showSnackbar("Error", "Gagal memuat data donasi: $e");
    } finally {
      loading.value = false;
    }
  }

  void processPayment(Map<String, dynamic> data) {
    if (repository.currentUser == null) {
      uiHandler.showSnackbar("Akses Ditolak", "Silakan login terlebih dahulu",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    bool isFix = data['fix_amount'] ?? false;

    if (isFix) {
      double amount = double.tryParse(data['nominal'].toString()) ?? 0;
      _executePaymentToApi(data['id'], amount, data['nama']);
    } else {
      uiHandler.showNominalDialog(data['nama'], (inputAmount) {
        _executePaymentToApi(data['id'], inputAmount, data['nama']);
      });
    }
  }

  Future<void> _executePaymentToApi(String donasiId, double amount, String donasiNama) async {
    try {
      uiHandler.showLoading();

      final response = await repository.invokeXenditPayment(donasiId, amount, donasiNama);

      uiHandler.hideLoading();

      final resData = response.data;
      if (resData['error'] != null) throw resData['error'];

      if (resData['invoice_url'] != null) {
        uiHandler.navigateToWebView(resData['invoice_url']);
      }

    } catch (e) {
      uiHandler.hideLoading();
      uiHandler.showSnackbar("Gagal", "Error: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  void updateFiltersAndSearch({
    String? query,
    String? wilayah,
    String? daerah,
    String? cabang,
    String? ranting,
  }) {
    if (query != null) searchQuery.value = query;
    selectedWilayah.value = wilayah;
    selectedDaerah.value = daerah;
    selectedCabang.value = cabang;
    selectedRanting.value = ranting;

    var temp = donasiList.toList();

    if (searchQuery.isNotEmpty) {
      temp = temp.where((item) =>
          item['nama'].toString().toLowerCase().contains(searchQuery.value.toLowerCase())
      ).toList();
    }

    if (selectedWilayah.value != null) {
      temp = temp.where((item) =>
      item['profiles']?['wilayah']?['nama'] == selectedWilayah.value
      ).toList();
    }
    if (selectedDaerah.value != null) {
      temp = temp.where((item) =>
      item['profiles']?['daerah']?['nama'] == selectedDaerah.value
      ).toList();
    }
    if (selectedCabang.value != null) {
      temp = temp.where((item) =>
      item['profiles']?['cabang']?['nama'] == selectedCabang.value
      ).toList();
    }
    if (selectedRanting.value != null) {
      temp = temp.where((item) =>
      item['profiles']?['ranting']?['nama'] == selectedRanting.value
      ).toList();
    }

    searchResults.assignAll(temp);
  }
}
