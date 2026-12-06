import 'package:aisyiyah_smartlife/components/button/Button_Nav.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:aisyiyah_smartlife/donasi/controllers/KelolaDonasi_controller.dart';
import 'package:aisyiyah_smartlife/donasi/views/FormDonasi_view.dart';
import 'package:aisyiyah_smartlife/donasi/views/components/CardDonasi.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class KelolaDonasi_view extends GetView<KelolaDonasi_controller> {
  const KelolaDonasi_view({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream_3,
      appBar: AppBar(
        title: Text(
          'Kelola Donasi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.green_1,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          ButtonNav_h1(
            icon: Icons.refresh,
            label: "Muat Ulang",
            onTap: () => controller.fetchDonasiByScope(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.green_1));
        }

        if (controller.donasiList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.volunteer_activism_outlined, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text(
                  "Belum ada data program donasi",
                  style: GoogleFonts.poppins(color: Colors.grey[500], fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchDonasiByScope(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.donasiList.length,
            itemBuilder: (context, index) {
              final donasi = controller.donasiList[index];
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CardDonasi(
                  data: donasi, 
                  isHistory: false,
                  onEdit: () async {
                    final result = await Get.to(() => const FormDonasi_view(), arguments: donasi);
                    if (result == true) controller.fetchDonasiByScope();
                  },
                  onDelete: () => _confirmDelete(context, donasi),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: Obx(() => (controller.roleFullAccess.value || controller.roleTipe != null)
          ? ButtonNav_h2(
              icon: Icons.add,
              label: "Tambah Program",
              onTap: () async {
                final result = await Get.to(() => const FormDonasi_view());
                if (result == true) {
                  controller.fetchDonasiByScope();
                }
              },
              color: AppColors.green_1,
              isActive: true,
            )
          : const SizedBox.shrink()),
    );
  }

  Widget _actionButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 18),
        onPressed: onTap,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        padding: EdgeInsets.zero,
      ),
    );
  }

  void _confirmDelete(BuildContext context, Map<String, dynamic> donasi) {
    Get.defaultDialog(
      title: "Hapus Program",
      middleText: "Yakin ingin menghapus '${donasi['nama']}'?",
      textConfirm: "Ya, Hapus",
      textCancel: "Batal",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: AppColors.green_1,
      onConfirm: () {
        Get.back();
        controller.deleteDonasi(donasi['id'], donasi['gambar']);
      },
    );
  }
}
