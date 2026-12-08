import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';

class ForgotPasswordController extends GetxController {
  final SupabaseClient supabase;

  ForgotPasswordController({SupabaseClient? supabaseClient})
      : supabase = supabaseClient ?? Supabase.instance.client;

  final isLoading = false.obs;
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  void togglePasswordVisibility() => isPasswordVisible.value = !isPasswordVisible.value;
  void toggleConfirmPasswordVisibility() => isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;

  // --- LANGKAH 1: Kirim OTP ke Email ---
  Future<void> sendOtpCode() async {
    if (!Get.find<ConnectivityService>().isConnected.value) {
      Get.snackbar("Offline", "Koneksi internet diperlukan untuk mengatur ulang password", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (emailController.text.isEmpty || !GetUtils.isEmail(emailController.text)) {
      Get.snackbar("Error", "Masukkan email yang valid", backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      await supabase.auth.resetPasswordForEmail(emailController.text.trim()).timeout(const Duration(seconds: 2));
      Get.find<AnalyticsService>().logCustomEvent('forgot_password_request', {'email': emailController.text.trim()});
      Get.snackbar("Sukses", "Kode OTP telah dikirim ke email Anda", backgroundColor: Colors.green, colorText: Colors.white);
      Get.toNamed(Routes.VERIFY_OTP);
    } on AuthException catch (e) {
      Get.snackbar("Gagal", e.message, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", "Terjadi kesalahan sistem", backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // --- LANGKAH 2: Verifikasi Kode OTP ---
  Future<void> verifyOtpCode() async {
    if (!Get.find<ConnectivityService>().isConnected.value) {
      Get.snackbar("Offline", "Koneksi internet diperlukan untuk verifikasi OTP", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    String otp = otpController.text.trim();
    if (otp.isEmpty || otp.length > 10 || !RegExp(r'^[0-9]+$').hasMatch(otp)) {
      Get.snackbar("Error", "Kode OTP harus berupa angka, minimal 1 digit dan maksimal 10 digit", backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await supabase.auth.verifyOTP(
        email: emailController.text.trim(),
        token: otp,
        type: OtpType.recovery,
      ).timeout(const Duration(seconds: 2));

      if (response.session != null) {
        Get.snackbar("Sukses", "OTP Valid. Silakan masukkan password baru.", backgroundColor: Colors.green, colorText: Colors.white);
        Get.toNamed(Routes.RESET_PASSWORD);
      }
    } on AuthException catch (e) {
      Get.snackbar("OTP Salah", e.message, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", "Gagal memverifikasi OTP", backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // --- LANGKAH 3: Simpan Password Baru ---
  Future<void> createNewPassword() async {
    if (!Get.find<ConnectivityService>().isConnected.value) {
      Get.snackbar("Offline", "Koneksi internet diperlukan untuk memperbarui password", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    String password = passwordController.text;
    if (password.length < 8 || !RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(password)) {
      Get.snackbar('Peringatan', 'Password minimal 8 karakter, mengandung huruf besar dan angka', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (password != confirmPasswordController.text) {
      Get.snackbar('Peringatan', 'Konfirmasi password tidak cocok', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      await supabase.auth.updateUser(
        UserAttributes(password: password.trim()),
      ).timeout(const Duration(seconds: 2));

      Get.snackbar("Sukses", "Password berhasil diubah, silakan masuk kembali.", backgroundColor: Colors.green, colorText: Colors.white);
      Get.offAllNamed(Routes.LOGIN);
    } on AuthException catch (e) {
      Get.snackbar("Gagal", e.message, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", "Gagal memperbarui password", backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
