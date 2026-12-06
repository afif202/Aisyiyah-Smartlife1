import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aisyiyah_smartlife/forgot_password/controllers/forgot_password_controller.dart';
import 'package:aisyiyah_smartlife/components/button/Button_PrimaryButton.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';

class ResetPasswordView extends GetView<ForgotPasswordController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kata Sandi Baru'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text_black_2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.security, size: 80, color: AppColors.green_2),
            const SizedBox(height: 24),
            const Text(
              'Buat Kata Sandi Baru',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pastikan kata sandi baru Anda kuat dan mudah diingat.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 40),
            Obx(() => TextField(
              controller: controller.passwordController,
              obscureText: !controller.isPasswordVisible.value,
              decoration: InputDecoration(
                labelText: 'Kata Sandi Baru',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(controller.isPasswordVisible.value ? Icons.visibility_off : Icons.visibility),
                  onPressed: controller.togglePasswordVisibility,
                ),
              ),
            )),
            const SizedBox(height: 20),
            Obx(() => TextField(
              controller: controller.confirmPasswordController,
              obscureText: !controller.isConfirmPasswordVisible.value,
              decoration: InputDecoration(
                labelText: 'Konfirmasi Kata Sandi',
                prefixIcon: const Icon(Icons.lock_reset),
                suffixIcon: IconButton(
                  icon: Icon(controller.isConfirmPasswordVisible.value ? Icons.visibility_off : Icons.visibility),
                  onPressed: controller.toggleConfirmPasswordVisibility,
                ),
              ),
            )),
            const SizedBox(height: 32),
            Obx(() => PrimaryButton(
                  isLoading: controller.isLoading.value,
                  onTap: controller.createNewPassword,
                  warna: AppColors.font_green_1,
                  text: "Simpan Kata Sandi",
                  animasi: Curves.easeInOut,
                )),
          ],
        ),
      ),
    );
  }
}
