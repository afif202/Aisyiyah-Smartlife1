import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:aisyiyah_smartlife/donasi/controllers/Donasi_controller.dart';
import 'package:aisyiyah_smartlife/donasi/controllers/RiwayatDonasi_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CardDonasi extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isHistory; 
  final VoidCallback? onEdit;   
  final VoidCallback? onDelete; 

  const CardDonasi({
    Key? key,
    required this.data,
    this.isHistory = false,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String title = isHistory
        ? (data['donasi_id']?['nama'] ?? 'Donasi Terhapus')
        : data['nama'] ?? '';

    final String image = isHistory
        ? (data['donasi_id']?['gambar'] ?? '')
        : data['gambar'] ?? '';

    String? nominalDisplay;
    if (isHistory) {
      nominalDisplay = _formatCurrency(data['nominal']);
    } else {
      bool isFix = data['fix_amount'] ?? false;
      if (isFix) {
        nominalDisplay = _formatCurrency(data['nominal']);
      }
    }

    String emblemText = "Aisyiyah";
    if (!isHistory && data['profiles'] != null) {
      final p = data['profiles'];
      if (p['ranting_id'] != null) {
        emblemText = p['ranting']?['nama'] ?? "Ranting";
      } else if (p['cabang_id'] != null) {
        emblemText = p['cabang']?['nama'] ?? "Cabang";
      } else if (p['daerah_id'] != null) {
        emblemText = p['daerah']?['nama'] ?? "Daerah";
      } else if (p['wilayah_id'] != null) {
        emblemText = p['wilayah']?['nama'] ?? "Wilayah";
      }
    }

    String? expiredText;
    String? timestampText;
    if (isHistory) {
      if (data['created_at'] != null) {
        try {
          DateTime dt = DateTime.parse(data['created_at']).toLocal();
          timestampText = DateFormat('d MMM y, HH:mm', 'id_ID').format(dt);
        } catch (_) {}
      }
      if (data['status']?.toString().toUpperCase() == 'PENDING' && data['expired_at'] != null) {
        try {
          DateTime localTime = DateTime.parse(data['expired_at']).toLocal();
          expiredText = DateFormat('d MMM y, HH:mm', 'id_ID').format(localTime);
        } catch (_) {}
      }
    } else {
      if (data['created_at'] != null) {
        try {
          DateTime dt = DateTime.parse(data['created_at']).toLocal();
          timestampText = "Dibuat: ${DateFormat('d MMM y', 'id_ID').format(dt)}";
        } catch (_) {}
      }
    }

    bool isManage = onEdit != null || onDelete != null;
    bool showPayButton = !isHistory || (isHistory && data['status'] == 'PENDING');

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight( // Menyeimbangkan tinggi kiri dan kanan
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch, // Membuat gambar setinggi konten teks
          children: [
            SizedBox(
              width: 120,
              child: Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_,__,___) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.only(right: 60),
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (nominalDisplay != null)
                          Text(
                            nominalDisplay,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.green_1),
                          ),
                        if (isHistory)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 2),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(data['status']).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    data['status'] ?? 'UNKNOWN',
                                    style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: _getStatusColor(data['status'])),
                                  ),
                                ),
                                if (timestampText != null) ...[
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      timestampText,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(fontSize: 9, color: Colors.grey[600]),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        if (expiredText != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_filled, size: 10, color: Colors.red),
                                const SizedBox(width: 4),
                                Text("Batas: $expiredText", style: GoogleFonts.poppins(fontSize: 10, color: Colors.red, fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        const Spacer(),
                        if (isManage)
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 32,
                                  child: ElevatedButton.icon(
                                    onPressed: onEdit,
                                    icon: const Icon(Icons.edit, size: 14, color: Colors.white),
                                    label: Text("Edit", style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: EdgeInsets.zero),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: OutlinedButton(
                                  onPressed: onDelete,
                                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, side: const BorderSide(color: Colors.red), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                                  child: const Icon(Icons.delete, size: 16, color: Colors.red),
                                ),
                              )
                            ],
                          )
                        else if (showPayButton)
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 32,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (isHistory) {
                                        Get.find<RiwayatDonasi_controller>().continuePayment(data['payment_link']);
                                      } else {
                                        Get.find<Donasi_controller>().processPayment(data);
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: isHistory ? Colors.orange : AppColors.green_1, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: EdgeInsets.zero),
                                    child: Text(isHistory ? "Lanjut Bayar" : "Donasi", style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: OutlinedButton(
                                  onPressed: () => Get.toNamed('/donasi/detail/${data['id']}'),
                                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, side: const BorderSide(color: AppColors.green_1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                                  child: const Icon(Icons.arrow_forward, size: 16, color: AppColors.green_1),
                                ),
                              )
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (!isHistory)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(12))),
                        child: Text(emblemText, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return "Rp 0";
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatCurrency.format(double.tryParse(amount.toString()) ?? 0);
  }

  Color _getStatusColor(String? status) {
    switch (status?.toUpperCase()) {
      case 'PAID': return Colors.green;
      case 'PENDING': return Colors.orange;
      case 'FAILED': return Colors.red;
      case 'EXPIRED': return Colors.grey;
      default: return Colors.black;
    }
  }
}
