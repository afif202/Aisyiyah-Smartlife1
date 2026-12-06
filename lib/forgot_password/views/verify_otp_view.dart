import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aisyiyah_smartlife/forgot_password/controllers/forgot_password_controller.dart';
import 'package:aisyiyah_smartlife/components/button/Button_PrimaryButton.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';

class VerifyOtpView extends GetView<ForgotPasswordController> {
  const VerifyOtpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi OTP'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text_black_2,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.mark_email_unread_outlined, size: 80, color: AppColors.green_2),
              const SizedBox(height: 24),
              const Text(
                'Masukkan Kode OTP',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'Kami telah mengirimkan kode OTP ke email ${controller.emailController.text}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: controller.otpController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
                decoration: const InputDecoration(
                  labelText: 'Kode OTP',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.pin),
                  counterText: "",
                ),
              ),
              const SizedBox(height: 32),
              Obx(() => PrimaryButton(
                    isLoading: controller.isLoading.value,
                    onTap: controller.verifyOtpCode,
                    warna: AppColors.font_green_1,
                    text: "Verifikasi Kode",
                    animasi: Curves.easeInOut,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
