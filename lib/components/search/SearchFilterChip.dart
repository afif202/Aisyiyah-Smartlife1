import 'dart:ui';

import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

Widget SearchFilterChip({
  required String hint,
  required RxnString selectedValue,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Obx(() {
      bool isSelected = selectedValue.value != null;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.font_green_1 : AppColors.cream_2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.font_green_1 : Colors.grey.shade500,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              selectedValue.value ?? hint,
              style: GoogleFonts.poppins(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: isSelected ? Colors.white : Colors.black54,
              size: 20,
            ),
          ],
        ),
      );
    }),
  );
}