import 'package:aisyiyah_smartlife/components/button/Button_Nav.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aisyiyah_smartlife/core/values/AppColors.dart';

class DonasiNominalDialog_view extends StatelessWidget {
  final String namaDonasi;
  final Function(double) onNominalSubmitted;

  DonasiNominalDialog_view({
    Key? key,
    required this.namaDonasi,
    required this.onNominalSubmitted,
  }) : super(key: key);

  final TextEditingController _nominalController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      elevation: 10,
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.green_1.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                color: AppColors.green_1,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            
            Text(
              "Nominal Donasi",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: AppColors.text_black_2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              namaDonasi,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 24),
            
            // TextField Area
            Container(
              decoration: BoxDecoration(
                color: AppColors.cream_3,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.green_2.withOpacity(0.3)),
              ),
              child: TextField(
                controller: _nominalController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green_1,
                ),
                decoration: InputDecoration(
                  prefixText: "Rp ",
                  prefixStyle: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.green_1,
                  ),
                  hintText: "10.000",
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[300],
                  ),
                  filled: true,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            Text(
              "Minimal donasi Rp 10.000",
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.grey[500],
                fontStyle: FontStyle.italic,
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Get.back(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      "Batal",
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ButtonNav_h2(
                    icon: Icons.payment_rounded,
                    label: "Bayar",
                    onTap: () {
                      String cleanInput = _nominalController.text.replaceAll(RegExp(r'[^0-9]'), '');
                      double amount = double.tryParse(cleanInput) ?? 0;

                      if (amount < 10000) {
                        Get.snackbar(
                          "Nominal Kurang",
                          "Minimal donasi adalah Rp 10.000",
                          backgroundColor: Colors.orange,
                          colorText: Colors.white,
                          snackPosition: SnackPosition.TOP, // Update to TOP as requested
                          margin: const EdgeInsets.all(15),
                          borderRadius: 15,
                        );
                      } else {
                        Get.back();
                        onNominalSubmitted(amount);
                      }
                    },
                    color: AppColors.green_1,
                    isActive: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
