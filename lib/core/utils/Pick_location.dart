import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Pick_location{
  final dynamic controller;
  Pick_location(this.controller);

  void pickWilayah() {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        child: Wrap(
          children: [
            ListTile(
              title: const Text("Semua Wilayah", style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: null,
                  daerah: controller.selectedDaerah.value,
                  cabang: controller.selectedCabang.value,
                  ranting: controller.selectedRanting.value,
                );
                Get.back();
              },
            ),
            ...controller.availableWilayah.map((w) => ListTile(
              title: Text(w),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: w,
                  daerah: controller.selectedDaerah.value,
                  cabang: controller.selectedCabang.value,
                  ranting: controller.selectedRanting.value,
                );
                Get.back();
              },
            )),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

// 2. Daerah Picker
  void pickDaerah() {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        child: Wrap(
          children: [
            ListTile(
              title: const Text("Semua Daerah", style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: controller.selectedWilayah.value,
                  daerah: null,
                  cabang: controller.selectedCabang.value,
                  ranting: controller.selectedRanting.value,
                );
                Get.back();
              },
            ),
            ...controller.availableDaerah.map((d) => ListTile(
              title: Text(d),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: controller.selectedWilayah.value,
                  daerah: d,
                  cabang: controller.selectedCabang.value,
                  ranting: controller.selectedRanting.value,
                );
                Get.back();
              },
            )),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

// 3. Cabang Picker
  void pickCabang() {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        child: Wrap(
          children: [
            ListTile(
              title: const Text("Semua Cabang", style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: controller.selectedWilayah.value,
                  daerah: controller.selectedDaerah.value,
                  cabang: null,
                  ranting: controller.selectedRanting.value,
                );
                Get.back();
              },
            ),
            ...controller.availableCabang.map((c) => ListTile(
              title: Text(c),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: controller.selectedWilayah.value,
                  daerah: controller.selectedDaerah.value,
                  cabang: c,
                  ranting: controller.selectedRanting.value,
                );
                Get.back();
              },
            )),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

// 4. Ranting Picker
  void pickRanting() {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        child: Wrap(
          children: [
            ListTile(
              title: const Text("Semua Ranting", style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: controller.selectedWilayah.value,
                  daerah: controller.selectedDaerah.value,
                  cabang: controller.selectedCabang.value,
                  ranting: null,
                );
                Get.back();
              },
            ),
            ...controller.availableRanting.map((r) => ListTile(
              title: Text(r),
              onTap: () {
                controller.updateFiltersAndSearch(
                  query: controller.searchQuery.value,
                  wilayah: controller.selectedWilayah.value,
                  daerah: controller.selectedDaerah.value,
                  cabang: controller.selectedCabang.value,
                  ranting: r,
                );
                Get.back();
              },
            )),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}