import 'package:aisyiyah_smartlife/components/button/Button_Nav.dart';
import 'package:aisyiyah_smartlife/components/empty/EmptyState_view.dart';
import 'package:aisyiyah_smartlife/components/search/SearchAndFilter.dart';
import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/core/utils/Pick_location.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:aisyiyah_smartlife/donasi/controllers/Donasi_controller.dart';
import 'package:aisyiyah_smartlife/donasi/views/RiwayatDonasi_view.dart';
import 'package:aisyiyah_smartlife/donasi/views/components/CardDonasi.dart';
import 'package:aisyiyah_smartlife/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';


class Donasi_view extends GetView<Donasi_controller> {
  Donasi_view({super.key});

  late final List<Map<String, dynamic>> filters = [
    {"hint":"Wilayah", "selectedValue":controller.selectedWilayah, "onTap": Pick_location(controller).pickWilayah},
    {"hint":"Daerah", "selectedValue":controller.selectedDaerah, "onTap": Pick_location(controller).pickDaerah},
    {"hint":"Cabang", "selectedValue":controller.selectedCabang, "onTap": Pick_location(controller).pickCabang},
    {"hint":"Ranting", "selectedValue":controller.selectedRanting, "onTap": Pick_location(controller).pickRanting}
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }

      return Scaffold(
        backgroundColor: AppColors.cream_3,
        appBar: AppBar(
          title: Text(
            'Program Donasi', // Judul
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.green_1,
          centerTitle: true,
          actions: [
            ButtonNav_h1(
              icon: Icons.shopping_cart_checkout,
              label: "Riwayat",
              onTap: () => Get.to(() => RiwayatDonasi_view()),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            SearchAndFilter(controller, filters),
            Expanded(
              child: Obx(() {
                final dataList = controller.hasActiveFilter
                    ? controller.searchResults
                    : controller.donasiList;

                if (dataList.isEmpty) {
                  return EmptyState_view(
                    title: "Belum ada program donasi",
                    message: controller.hasActiveFilter
                        ? "Tidak ada program donasi yang sesuai dengan filter Anda"
                        : "Program donasi belum tersedia saat ini",
                    icon: controller.hasActiveFilter ? Icons.search_off : Icons.volunteer_activism_outlined,
                    onRetry: Get.find<ConnectivityService>().isConnected.value ? () => controller.fetchDonasi() : null,
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    // Maksimal 2 grid untuk card persegi panjang
                    int crossCount = constraints.maxWidth > 800 ? 2 : 1;

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: dataList.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        mainAxisExtent: 155, // Tinggi fixed sesuai tinggi CardDonasi (termasuk timestamp & status)
                      ),
                      itemBuilder: (context, index) =>
                          CardDonasi(data: dataList[index], isHistory: false),
                    );
                  },
                );
              }),
            ),
          ],
        ),
        floatingActionButton: Obx(() => controller.isPimpinan.value
            ? ButtonNav_h2(
                icon: Icons.add,
                label: "Tambah Donasi",
                onTap: () => Get.toNamed(Routes.KELOLADONASI),
                color: AppColors.green_1,
                isActive: true,
              )
            : const SizedBox.shrink()),
      );
    });
  }




}