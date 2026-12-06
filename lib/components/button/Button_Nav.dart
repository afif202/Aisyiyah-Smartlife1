import 'package:aisyiyah_smartlife/core/values/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ButtonNav_h1: Khusus untuk diletakkan di Header / AppBar
/// Biasanya digunakan untuk tombol "Kembali" atau aksi utama di top bar.
class ButtonNav_h1 extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const ButtonNav_h1({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            margin:  EdgeInsets.only(left: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: color.withOpacity(0.5), width: 1),
              borderRadius: BorderRadius.circular(20),
              color: color.withOpacity(0.1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ButtonNav_h2: Fleksibel untuk di manapun (Halaman, Card, dll)
/// Memiliki state 'isActive' untuk memberikan feedback visual yang lebih kuat.
class ButtonNav_h2 extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final BoxDecoration? decoration;
  final bool isActive;
  final double fontSize;
  final double iconSize;
  final EdgeInsets padding;
  final bool isFullWidth;

  const ButtonNav_h2({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    this.decoration,
    this.isActive = false,
    this.fontSize = 12,
    this.iconSize = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: padding,
      decoration: decoration ?? BoxDecoration(
        color: isActive ? color : AppColors.cream_1,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.5), width: 1.2),
        boxShadow: [
          if (isActive)
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? Colors.white : color,
            size: iconSize,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: isActive ? Colors.white : color,
                fontWeight: FontWeight.bold,
                fontSize: fontSize,
              ),
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: isFullWidth ? SizedBox(width: double.infinity, child: content) : content,
      ),
    );
  }
}
