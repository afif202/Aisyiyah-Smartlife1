import 'package:aisyiyah_smartlife/components/search/SearchFilterChip.dart';
import 'package:aisyiyah_smartlife/core/utils/Pick_location.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

  Widget SearchAndFilter(dynamic controller, List<Map<String, dynamic>> filters) {

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      color: AppColors.cream_3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SEARCH BOX
          TextField(
            controller: controller.searchController,
            onChanged: (value) => controller.updateFiltersAndSearch(
              query: value,
              ranting: controller.selectedRanting.value,
              cabang: controller.selectedCabang.value,
              daerah: controller.selectedDaerah.value,
              wilayah: controller.selectedWilayah.value,
            ),
            decoration: InputDecoration(
              hintText: 'Cari UMKM...',
              filled: true,
              fillColor: AppColors.cream_3,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: Colors.grey.shade600),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: AppColors.font_green_1, width: 3),
              ),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.searchController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  controller.searchController.clear();
                  controller.updateFiltersAndSearch(
                    query: "",
                    ranting: controller.selectedRanting.value,
                    cabang: controller.selectedCabang.value,
                    daerah: controller.selectedDaerah.value,
                    wilayah: controller.selectedWilayah.value,
                  );
                },
              )
                  : null,
            ),
          ),

          const SizedBox(height: 12),

          // FILTER ROW (Scrollable Horizontal)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filters.map((filter){
                return Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: SearchFilterChip(hint: filter["hint"], selectedValue: filter["selectedValue"], onTap: filter["onTap"]),
                );
            }).toList(),
            ),
          ),
        ],
      ),
    );
  }
