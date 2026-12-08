import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/donasi/views/XenditWebView_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RiwayatDonasi_controller extends GetxController {
  final SupabaseClient _supabase;
  final void Function(String url)? _openWebView;

  RiwayatDonasi_controller({
    SupabaseClient? supabaseClient,
    void Function(String url)? openWebView,
  })  : _supabase = supabaseClient ?? Supabase.instance.client,
        _openWebView = openWebView;

  var riwayatList = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRiwayat();
  }

  Future<void> fetchRiwayat() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      if (!Get.find<ConnectivityService>().isConnected.value) {
        if (riwayatList.isEmpty) isLoading.value = false;
        return;
      }

      isLoading.value = true;

      // Join tabel transaksi dengan tabel donasi
      // Agar bisa menampilkan Judul dan Gambar Donasi di card riwayat
      final response = await _supabase
          .from('transaksi_rk')
          .select('*, donasi_id(nama, gambar)')
          .eq('profiles_id', user.id) // Filter hanya milik user login
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 2));

      final data = List<Map<String, dynamic>>.from(response);
      riwayatList.assignAll(data);

    } catch (e) {
      print("Error fetchRiwayat: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Dipanggil saat tombol "Lanjut Bayar" diklik di CardDonasi
  void continuePayment(String? paymentLink) {
    if (paymentLink != null && paymentLink.isNotEmpty) {
      if (_openWebView != null) {
        _openWebView!(paymentLink);
      } else {
        Get.to(() => XenditWebView_view(url: paymentLink));
      }
    } else {
      Get.snackbar("Gagal", "Link pembayaran tidak valid atau kadaluarsa",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> refreshData() async => await fetchRiwayat();
}