import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:aisyiyah_smartlife/donasi/views/XenditWebView_view.dart';
import 'package:aisyiyah_smartlife/donasi/views/components/DonasiNominalDialog_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Donasi_controller extends GetxController {
  final SupabaseClient _supabase;
  final Box _cacheBox;
  final void Function(String url, String donationName, double amount)? _openWebView;
  final void Function(String namaDonasi, void Function(double) onSubmitted)? _showNominalDialog;

  Donasi_controller({
    SupabaseClient? supabaseClient,
    Box? cacheBox,
    void Function(String url, String donationName, double amount)? openWebView,
    void Function(String namaDonasi, void Function(double) onSubmitted)? showNominalDialog,
  })  : _supabase = supabaseClient ?? Supabase.instance.client,
        _cacheBox = cacheBox ?? Hive.box('donasi_cache'),
        _openWebView = openWebView,
        _showNominalDialog = showNominalDialog;

  // State Data
  var donasiList = <Map<String, dynamic>>[].obs; // Data asli
  var searchResults = <Map<String, dynamic>>[].obs; // Data hasil filter/search
  var loading = true.obs;

  // Filter & Search State
  var searchQuery = ''.obs;
  var selectedWilayah = RxnString();
  var selectedDaerah = RxnString();
  var selectedCabang = RxnString();
  var selectedRanting = RxnString();

  // Controller untuk Textfield Search
  final searchController = TextEditingController();

  // Role Access State
  var isPimpinan = false.obs;

  // Helper untuk cek apakah sedang ada filter aktif
  bool get hasActiveFilter =>
      searchQuery.isNotEmpty ||
          selectedWilayah.value != null ||
          selectedDaerah.value != null ||
          selectedCabang.value != null ||
          selectedRanting.value != null;

  // Data Lokasi
  var availableWilayah = <String>[].obs;
  var availableDaerah = <String>[].obs;
  var availableCabang = <String>[].obs;
  var availableRanting = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadCachedData();
    fetchDonasi();
    fetchRegions();
    checkPimpinanStatus();

    // Refresh when online
    ever(Get.find<ConnectivityService>().isConnected, (bool connected) {
      if (connected && donasiList.isEmpty) {
        fetchDonasi();
        fetchRegions();
      }
    });
  }

  void loadCachedData() {
    final cachedDonasi = _cacheBox.get('donasi_list');
    if (cachedDonasi != null && cachedDonasi is List) {
      donasiList.assignAll(
        cachedDonasi.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
      searchResults.assignAll(donasiList);
    }

    final cachedRegions = _cacheBox.get('regions');
    if (cachedRegions != null && cachedRegions is Map) {
      final regions = Map<String, dynamic>.from(cachedRegions);
      availableWilayah.assignAll(List<String>.from(regions['wilayah'] ?? []));
      availableDaerah.assignAll(List<String>.from(regions['daerah'] ?? []));
      availableCabang.assignAll(List<String>.from(regions['cabang'] ?? []));
      availableRanting.assignAll(List<String>.from(regions['ranting'] ?? []));
    }
    
    if (donasiList.isNotEmpty) loading.value = false;
  }

  Future<void> fetchRegions() async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      final resWil = await _supabase.from('wilayah').select('nama').timeout(const Duration(seconds: 2));
      availableWilayah.assignAll(List<String>.from(resWil.map((e) => e['nama'])));

      final resDae = await _supabase.from('daerah').select('nama').timeout(const Duration(seconds: 2));
      availableDaerah.assignAll(List<String>.from(resDae.map((e) => e['nama'])));

      final resCab = await _supabase.from('cabang').select('nama').timeout(const Duration(seconds: 2));
      availableCabang.assignAll(List<String>.from(resCab.map((e) => e['nama'])));

      final resRan = await _supabase.from('ranting').select('nama').timeout(const Duration(seconds: 2));
      availableRanting.assignAll(List<String>.from(resRan.map((e) => e['nama'])));

      await _cacheBox.put('regions', {
        'wilayah': availableWilayah.toList(),
        'daerah': availableDaerah.toList(),
        'cabang': availableCabang.toList(),
        'ranting': availableRanting.toList(),
      });
    } catch (e) {
      print("Error fetching regions: $e");
    }
  }

  /// Mengecek apakah user memiliki role pimpinan (wilayah/daerah/cabang/ranting)
  Future<void> checkPimpinanStatus() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Ambil profile dan join ke tabel role
      final response = await _supabase
          .from('profiles')
          .select('role:role_id (tipe)')
          .eq('id', user.id)
          .maybeSingle();

      if (response != null && response['role'] != null) {
        String tipeRole = response['role']['tipe'].toString().toLowerCase();
        
        // Cek apakah mengandung kata kunci wilayah, daerah, cabang, atau ranting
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

  /// Mengambil semua data donasi dari Supabase
  Future<void> fetchDonasi() async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) {
        updateFiltersAndSearch();
        if (donasiList.isEmpty) loading.value = false;
        return;
      }

      if (donasiList.isEmpty) loading.value = true;

      // Select donasi dan join ke tabel profiles serta region terkait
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
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 2));

      final List<Map<String, dynamic>> data =
      (response as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

      donasiList.assignAll(data);
      await _cacheBox.put('donasi_list', data);
      updateFiltersAndSearch(); // Terapkan filter yang mungkin sudah ada

    } catch (e) {
      print("ERR fetchDonasi: $e");
      updateFiltersAndSearch();
    } finally {
      loading.value = false;
    }
  }

  /// LOGIC 1: Menentukan Alur (Fixed atau Input)
  void processPayment(Map<String, dynamic> data) {
    // Cek Auth
    if (_supabase.auth.currentUser == null) {
      Get.snackbar("Akses Ditolak", "Silakan login terlebih dahulu",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    bool isFix = data['fix_amount'] ?? false;

    // Log Analytics: Click Donation
    Get.find<AnalyticsService>().logClickDonation(data['id']?.toString() ?? '', data['nama'] ?? '');

    if (isFix) {
      // Jalur A: Nominal Fix -> Langsung Bayar
      double amount = double.tryParse(data['nominal'].toString()) ?? 0;
      _executePaymentToApi(data['id'], amount, data['nama']);
    } else {
      // Jalur B: Nominal Bebas -> Panggil Modal UI
      if (_showNominalDialog != null) {
        _showNominalDialog!(data['nama'], (inputAmount) {
          _executePaymentToApi(data['id'], inputAmount, data['nama']);
        });
      } else {
        Get.dialog(
          DonasiNominalDialog_view(
            namaDonasi: data['nama'],
            onNominalSubmitted: (inputAmount) {
              // Logic dijalankan setelah user submit modal
              _executePaymentToApi(data['id'], inputAmount, data['nama']);
            },
          ),
        );
      }
    }
  }

  @visibleForTesting
  Future<void> executePaymentToApiForTest(String donasiId, double amount, String donasiNama) =>
      _executePaymentToApi(donasiId, amount, donasiNama);

  /// LOGIC 2: Komunikasi ke API / Edge Function
  Future<void> _executePaymentToApi(String donasiId, double amount, String donasiNama) async {
    try {
      // Tampilkan Loading Indicator standard GetX
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await _supabase.functions.invoke(
        'xendit-payment',
        body: {
          'donasi_id': donasiId,
          'input_amount': amount,
          'description': "Donasi: $donasiNama",
        },
      );

      Get.back(); // Tutup Loading

      final resData = response.data;
      if (resData['error'] != null) throw resData['error'];

      // Navigasi ke WebView
      if (resData['invoice_url'] != null) {
        if (_openWebView != null) {
          _openWebView!(resData['invoice_url'], donasiNama, amount);
        } else {
          Get.to(() => XenditWebView_view(
                url: resData['invoice_url'],
                donationName: donasiNama,
                amount: amount,
              ));
        }
      }

    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back(); // Safety close loading
      Get.snackbar("Gagal", "Error: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }



  /// Logika Filter & Search Client-Side
  void updateFiltersAndSearch({
    String? query,
    String? wilayah,
    String? daerah,
    String? cabang,
    String? ranting,
  }) {
    // Update State
    if (query != null) {
      searchQuery.value = query;
      if (query.isNotEmpty) {
        Get.find<AnalyticsService>().logUseSearch(query, 'donasi');
      }
    }
    selectedWilayah.value = wilayah;
    selectedDaerah.value = daerah;
    selectedCabang.value = cabang;
    selectedRanting.value = ranting;

    // Lakukan Filtering pada list lokal
    var temp = donasiList.toList();

    // 1. Filter Search Text
    if (searchQuery.isNotEmpty) {
      temp = temp.where((item) =>
          item['nama'].toString().toLowerCase().contains(searchQuery.value.toLowerCase())
      ).toList();
    }

    // 2. Filter Wilayah/Daerah/Cabang/Ranting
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