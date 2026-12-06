import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aisyiyah_smartlife/routes/app_pages.dart';

abstract class IForgotPasswordRepository {
  Future<void> resetPasswordForEmail(String email);
  Future<AuthResponse> verifyOTP({required String email, required String token, required OtpType type});
  Future<UserResponse> updateUser(String password);
}

abstract class IForgotPasswordUIHandler {
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText});
  void navigateToVerifyOtp();
  void navigateToResetPassword();
  void navigateToLogin();
}

class ForgotPasswordRepositoryImpl implements IForgotPasswordRepository {
  final SupabaseClient supabase;
  ForgotPasswordRepositoryImpl(this.supabase);

  @override
  Future<void> resetPasswordForEmail(String email) async {
    await supabase.auth.resetPasswordForEmail(email);
  }

  @override
  Future<AuthResponse> verifyOTP({required String email, required String token, required OtpType type}) async {
    return await supabase.auth.verifyOTP(email: email, token: token, type: type);
  }

  @override
  Future<UserResponse> updateUser(String password) async {
    return await supabase.auth.updateUser(UserAttributes(password: password));
  }
}

class ForgotPasswordUIHandlerImpl implements IForgotPasswordUIHandler {
  @override
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText}) {
    Get.snackbar(title, message, backgroundColor: backgroundColor, colorText: colorText);
  }

  @override
  void navigateToVerifyOtp() {
    Get.toNamed(Routes.VERIFY_OTP);
  }

  @override
  void navigateToResetPassword() {
    Get.toNamed(Routes.RESET_PASSWORD);
  }

  @override
  void navigateToLogin() {
    Get.offAllNamed(Routes.LOGIN);
  }
}

class TestForgotPasswordController extends GetxController {
  final IForgotPasswordRepository repository;
  final IForgotPasswordUIHandler uiHandler;

  TestForgotPasswordController({
    required this.repository,
    required this.uiHandler,
  });

  final isLoading = false.obs;
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  void togglePasswordVisibility() => isPasswordVisible.value = !isPasswordVisible.value;
  void toggleConfirmPasswordVisibility() => isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;

  Future<void> sendOtpCode() async {
    if (emailController.text.isEmpty || !GetUtils.isEmail(emailController.text)) {
      uiHandler.showSnackbar("Error", "Masukkan email yang valid", backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      await repository.resetPasswordForEmail(emailController.text.trim());
      uiHandler.showSnackbar("Sukses", "Kode OTP telah dikirim ke email Anda", backgroundColor: Colors.green, colorText: Colors.white);
      uiHandler.navigateToVerifyOtp();
    } on AuthException catch (e) {
      uiHandler.showSnackbar("Gagal", e.message, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } catch (e) {
      uiHandler.showSnackbar("Error", "Terjadi kesalahan sistem", backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtpCode() async {
    String otp = otpController.text.trim();
    if (otp.isEmpty || otp.length > 10 || !RegExp(r'^[0-9]+$').hasMatch(otp)) {
      uiHandler.showSnackbar("Error", "Kode OTP harus berupa angka, minimal 1 digit dan maksimal 10 digit", backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await repository.verifyOTP(
        email: emailController.text.trim(),
        token: otp,
        type: OtpType.recovery,
      );

      if (response.session != null) {
        uiHandler.showSnackbar("Sukses", "OTP Valid. Silakan masukkan password baru.", backgroundColor: Colors.green, colorText: Colors.white);
        uiHandler.navigateToResetPassword();
      }
    } on AuthException catch (e) {
      uiHandler.showSnackbar("OTP Salah", e.message, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } catch (e) {
      uiHandler.showSnackbar("Error", "Gagal memverifikasi OTP", backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createNewPassword() async {
    String password = passwordController.text;
    if (password.length < 8 || !RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(password)) {
      uiHandler.showSnackbar('Peringatan', 'Password minimal 8 karakter, mengandung huruf besar dan angka', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (password != confirmPasswordController.text) {
      uiHandler.showSnackbar('Peringatan', 'Konfirmasi password tidak cocok', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      await repository.updateUser(password.trim());
      uiHandler.showSnackbar("Sukses", "Password berhasil diubah, silakan masuk kembali.", backgroundColor: Colors.green, colorText: Colors.white);
      uiHandler.navigateToLogin();
    } on AuthException catch (e) {
      uiHandler.showSnackbar("Gagal", e.message, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } catch (e) {
      uiHandler.showSnackbar("Error", "Gagal memperbarui password", backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
