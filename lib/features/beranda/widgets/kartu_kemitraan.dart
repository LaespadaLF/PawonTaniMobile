import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:flutter/material.dart';

class PartnershipCard extends StatelessWidget {
  final VoidCallback? onTap;

  const PartnershipCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A2E22) : WarnaAplikasi.bgLightGreen2;
    final borderColor = isDark ? const Color(0xFF2A4A32) : WarnaAplikasi.greenPill;
    final iconBoxBg = isDark ? const Color(0xFF283A2E) : WarnaAplikasi.bgSuccessLight2;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGrayGreen;
    final iconColor = isDark ? const Color(0xFF81C784) : WarnaAplikasi.primaryDark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left Sprout Icon Container
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBoxBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.eco_rounded,
                color: iconColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Middle Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Kemitraan Paktani & Bulog',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 11,
                        color: subColor,
                        height: 1.35,
                      ),
                      children: [
                        const TextSpan(text: 'Hasil panen yang '),
                        TextSpan(
                          text: 'terverifikasi otomatis',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const TextSpan(
                          text: ' masuk kuota lelang bersama mitra pupuk Pupuk Indonesia & Bulog.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Right Chevron
            Icon(
              Icons.chevron_right_rounded,
              color: subColor,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
