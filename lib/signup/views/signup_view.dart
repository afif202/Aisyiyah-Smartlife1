import 'package:aisyiyah_smartlife/signup/controllers/signup_controller.dart';
import 'package:aisyiyah_smartlife/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';

class SignUp_view extends GetView<SignUp_controller> {
  const SignUp_view({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream_3,
      appBar: AppBar(
        title: const Text("Pendaftaran Akun"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        leading: Obx(() => controller.currentStep.value > 1 && controller.getStepType(controller.currentStep.value) != 'success'
            ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: controller.prevStep)
            : IconButton(icon: const Icon(Icons.arrow_back), onPressed: controller.BackToLogin)),
      ),
      body: Obx(() {
        String stepType = controller.getStepType(controller.currentStep.value);
        return Column(
          children: [
            if (stepType != 'success') _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: _buildCurrentStepContent(stepType),
              ),
            ),
            if (stepType != 'success' && stepType != 'membership') _buildBottomButtons(),
          ],
        );
      }),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Langkah ${controller.currentStep.value} dari ${controller.totalSteps - 1}",
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.font_green_1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: controller.currentStep.value / (controller.totalSteps - 1),
            backgroundColor: Colors.grey[300],
            color: AppColors.font_green_1,
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepContent(String stepType) {
    switch (stepType) {
      case 'membership':
        return _stepMembership();
      case 'email':
        return _stepEmail();
      case 'name':
        return _stepName();
      case 'phone':
        return _stepPhone();
      case 'location':
        return _stepLocation();
      case 'password':
        return _stepPassword();
      case 'success':
        return _stepSuccess();
      default:
        return const Center(child: Text("Memuat..."));
    }
  }

  Widget _stepMembership() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Selamat Datang!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.font_green_1)),
        const SizedBox(height: 8),
        const Text("Untuk memulai pendaftaran, mohon konfirmasi status keanggotaan Anda.", style: TextStyle(color: Colors.grey, fontSize: 16)),
        const SizedBox(height: 40),
        const Text("Apakah anda anggota Aisyiyah?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: () => controller.setMemberStatus(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.font_green_1, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text("Ya, Saya anggota Aisyiyah", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: OutlinedButton(
            onPressed: () => controller.setMemberStatus(false),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.font_green_1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text("Tidak, Saya bukan anggota Aisyiyah", style: TextStyle(color: AppColors.font_green_1, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _stepEmail() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Alamat Email", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.font_green_1)),
        const SizedBox(height: 8),
        Text(controller.isGoogleAuth.value ? "Email Anda telah diverifikasi oleh Google." : "Gunakan email aktif Anda.", style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        TextField(
          controller: controller.emailController,
          readOnly: controller.isGoogleAuth.value,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email *',
            prefixIcon: const Icon(Icons.email_outlined),
            border: const OutlineInputBorder(),
            filled: controller.isGoogleAuth.value,
            fillColor: controller.isGoogleAuth.value ? Colors.grey[200] : null,
          ),
        ),
      ],
    );
  }

  Widget _stepName() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Siapa nama Anda?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.font_green_1)),
        const SizedBox(height: 8),
        const Text("Lengkapi nama untuk profil akun Anda.", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        TextField(
          controller: controller.firstNameController,
          decoration: const InputDecoration(labelText: 'Nama Depan *', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller.lastNameController,
          decoration: const InputDecoration(labelText: 'Nama Belakang (Opsional)', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
        ),
      ],
    );
  }

  Widget _stepPhone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Nomor Telepon", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.font_green_1)),
        const SizedBox(height: 8),
        const Text("Nomor ini digunakan untuk mempermudah komunikasi.", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        TextField(
          controller: controller.phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'No. Telepon (Opsional)', prefixIcon: Icon(Icons.phone_outlined), border: OutlineInputBorder()),
        ),
      ],
    );
  }

  Widget _stepLocation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Lokasi Keanggotaan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.font_green_1)),
        const SizedBox(height: 8),
        const Text("Pilih lokasi sesuai struktur organisasi Aisyiyah.", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        Obx(() => DropdownButtonFormField<String>(
          value: controller.selectedWilayahId.value,
          decoration: const InputDecoration(labelText: 'Wilayah (Provinsi) *', border: OutlineInputBorder()),
          items: controller.wilayahList.map((item) => DropdownMenuItem(value: item['id'] as String, child: Text(item['provinsi'] ?? '-'))).toList(),
          onChanged: (val) { if (val != null) { controller.selectedWilayahId.value = val; controller.fetchDaerah(val); } },
        )),
        const SizedBox(height: 16),
        Obx(() => DropdownButtonFormField<String>(
          value: controller.selectedDaerahId.value,
          decoration: const InputDecoration(labelText: 'Daerah (Kab/Kota) *', border: OutlineInputBorder()),
          items: controller.daerahList.map((item) => DropdownMenuItem(value: item['id'] as String, child: Text(item['daerah'] ?? '-'))).toList(),
          onChanged: (val) { if (val != null) { controller.selectedDaerahId.value = val; controller.fetchCabang(val); } },
        )),
        const SizedBox(height: 16),
        Obx(() => DropdownButtonFormField<String>(
          value: controller.selectedCabangId.value,
          decoration: const InputDecoration(labelText: 'Cabang *', border: OutlineInputBorder()),
          items: controller.cabangList.map((item) => DropdownMenuItem(value: item['id'] as String, child: Text(item['cabang'] ?? '-'))).toList(),
          onChanged: (val) { if (val != null) { controller.selectedCabangId.value = val; controller.fetchRanting(val); } },
        )),
        const SizedBox(height: 16),
        Obx(() => DropdownButtonFormField<String>(
          value: controller.selectedRantingId.value,
          decoration: const InputDecoration(labelText: 'Ranting (Opsional)', border: OutlineInputBorder()),
          items: controller.rantingList.map((item) => DropdownMenuItem(value: item['id'] as String, child: Text(item['ranting'] ?? '-'))).toList(),
          onChanged: (val) => controller.selectedRantingId.value = val,
        )),
      ],
    );
  }

  Widget _stepPassword() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Buat Kata Sandi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.font_green_1)),
        const SizedBox(height: 8),
        const Text("Minimal 6 karakter untuk keamanan akun Anda.", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        TextField(
          controller: controller.passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Kata Sandi *', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller.confirmPasswordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Konfirmasi Kata Sandi *', prefixIcon: Icon(Icons.lock_reset), border: OutlineInputBorder()),
        ),
      ],
    );
  }

  Widget _stepSuccess() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.check_circle_outline, size: 100, color: AppColors.font_green_1),
          const SizedBox(height: 24),
          const Text("Pendaftaran Berhasil!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.font_green_1)),
          const SizedBox(height: 12),
          const Text("Data Anda telah kami simpan. Klik tombol di bawah untuk menyelesaikan pendaftaran dan masuk ke aplikasi.", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 60),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: controller.isLoading.value ? null : controller.handleSignUp,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.font_green_1, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: controller.isLoading.value
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Selesaikan & Masuk ke Beranda", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: controller.prevStep,
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), side: const BorderSide(color: AppColors.font_green_1)),
              child: const Text("Kembali", style: TextStyle(color: AppColors.font_green_1, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: controller.isLoading.value ? null : controller.nextStep,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.font_green_1, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
              child: controller.isLoading.value
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("Lanjut", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
