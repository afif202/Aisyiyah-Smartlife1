import 'package:aisyiyah_smartlife/components/button/Button_Nav.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:aisyiyah_smartlife/donasi/controllers/FormDonasi_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class FormDonasi_view extends StatelessWidget {
  const FormDonasi_view({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FormDonasi_controller());
    final isEdit = controller.editId != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Program' : 'Program Baru',
          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.green_1,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Obx(() => Column(
            children: [
              // Progress Indicator (Custom style matching UMKM)
              _buildProgressIndicator(controller.currentStep.value),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: controller.currentStep.value == 1 
                      ? _buildStep1(controller) 
                      : _buildStep2(controller),
                ),
              ),
              // Navigation Buttons
              _buildNavigationButtons(controller, isEdit),
            ],
          )),
    );
  }

  Widget _buildProgressIndicator(int step) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
      child: Row(
        children: [
          _stepCircle(1, "Informasi Program", step >= 1),
          Expanded(child: Container(height: 2, color: step >= 2 ? AppColors.green_1 : Colors.grey[300])),
          _stepCircle(2, "Nominal & Rincian", step >= 2),
        ],
      ),
    );
  }

  Widget _stepCircle(int number, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? AppColors.green_1 : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: isActive ? AppColors.green_1 : Colors.grey[400]!),
          ),
          child: Center(
            child: Text(
              number.toString(),
              style: TextStyle(color: isActive ? Colors.white : Colors.grey[400], fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: isActive ? AppColors.green_1 : Colors.grey[400])),
      ],
    );
  }

  Widget _buildStep1(FormDonasi_controller controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Foto Program Donasi", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        Text("Gunakan foto yang relevan dan menggugah agar program donasi lebih dipercaya.", 
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => _showPickerSheet(controller),
          child: Obx(() {
            final file = controller.selectedImage.value;
            final url = controller.currentImageUrl.value;
            return Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: file != null
                  ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(file, fit: BoxFit.cover))
                  : (url.isNotEmpty
                      ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image)))
                      : Center(child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                            Text("Tambah Foto", style: GoogleFonts.poppins(color: Colors.grey)),
                          ],
                        ))),
            );
          }),
        ),
        const SizedBox(height: 24),
        _buildTextField(
          "Nama Program", 
          "Contoh: Infaq Pembangunan Masjid", 
          controller.namaController,
          description: "Berikan nama program yang jelas dan singkat.",
        ),
        const SizedBox(height: 24),
        _buildTextField(
          "Deskripsi Program", 
          "Jelaskan tujuan dan rincian donasi...", 
          controller.deskripsiController, 
          maxLines: 4,
          description: "Berikan alasan mengapa orang harus berdonasi ke program ini.",
        ),
      ],
    );
  }

  Widget _buildStep2(FormDonasi_controller controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Pengaturan Nominal", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
        Text("Tentukan apakah donasi memiliki nominal tetap atau bebas.", 
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 20),
        
        Obx(() => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: controller.fixAmount.value ? AppColors.green_1.withOpacity(0.05) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: controller.fixAmount.value ? AppColors.green_1 : Colors.grey[300]!),
          ),
          child: Column(
            children: [
              CheckboxListTile(
                activeColor: AppColors.green_1,
                title: Text("Terapkan Nominal Tetap", style: GoogleFonts.poppins(fontSize: 14, fontWeight: controller.fixAmount.value ? FontWeight.w600 : FontWeight.normal)),
                subtitle: Text(controller.fixAmount.value ? "User mendonasi dengan jumlah tertentu" : "User bebas memasukkan jumlah", style: GoogleFonts.poppins(fontSize: 11)),
                value: controller.fixAmount.value,
                onChanged: (val) => controller.fixAmount.value = val ?? false,
              ),
              if (controller.fixAmount.value)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _buildTextField(
                    "Nominal Donasi (Rp)", 
                    "Contoh: 50000", 
                    controller.nominalController, 
                    keyboardType: TextInputType.number,
                    icon: Icons.payments_outlined
                  ),
                )
            ],
          ),
        )),
        
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1), 
            borderRadius: BorderRadius.circular(12), 
            border: Border.all(color: Colors.orange.withOpacity(0.3))
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.orange, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text("Program ini akan ditinjau sebelum dipublikasikan.", style: GoogleFonts.poppins(fontSize: 12, color: Colors.orange[800], fontWeight: FontWeight.w500))),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildNavigationButtons(FormDonasi_controller controller, bool isEdit) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          if (controller.currentStep.value == 2)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ButtonNav_h2(
                  icon: Icons.arrow_back,
                  label: "Kembali",
                  color: Colors.grey,
                  onTap: controller.previousStep,
                ),
              ),
            ),
          Expanded(
            child: controller.currentStep.value == 1
                ? ButtonNav_h2(
                    icon: Icons.arrow_forward,
                    label: "Lanjut",
                    color: AppColors.green_1,
                    isActive: true,
                    onTap: controller.nextStep,
                  )
                : ButtonNav_h2(
                    icon: Icons.save,
                    label: isEdit ? 'Update Program' : 'Simpan Program',
                    color: AppColors.green_1,
                    isActive: true,
                    onTap: controller.saveDonasi,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {int maxLines = 1, IconData? icon, String? description, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        if (description != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(description, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600])),
          ),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
            prefixIcon: icon != null ? Icon(icon, color: AppColors.green_1, size: 20) : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.green_1, width: 2)),
          ),
        ),
      ],
    );
  }

  void _showPickerSheet(FormDonasi_controller controller) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Pilih Sumber Gambar", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _pickerItem(Icons.photo_library, "Galeri", () { Get.back(); controller.pickImage(ImageSource.gallery); }),
                _pickerItem(Icons.camera_alt, "Kamera", () { Get.back(); controller.pickImage(ImageSource.camera); }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pickerItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.green_1.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.green_1, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
