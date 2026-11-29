import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:flutter/material.dart';
import 'package:pawon_mobile/features/panen/models/item_panen.dart';

class SaveSuccessDialog extends StatelessWidget {
  final HarvestItem item;
  final VoidCallback onViewDetail;
  final VoidCallback? onDownloadPdf;
  final VoidCallback onBackToList;

  const SaveSuccessDialog({
    super.key,
    required this.item,
    required this.onViewDetail,
    this.onDownloadPdf,
    required this.onBackToList,
  });

  static Future<void> show(
    BuildContext context, {
    required HarvestItem item,
    required VoidCallback onViewDetail,
    VoidCallback? onDownloadPdf,
    required VoidCallback onBackToList,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => SaveSuccessDialog(
        item: item,
        onViewDetail: onViewDetail,
        onDownloadPdf: onDownloadPdf,
        onBackToList: onBackToList,
      ),
    );
  }

  String _formatNumber(double number) {
    final intVal = number.toInt();
    final str = intVal.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : const Color(0xFF5A7264);
    final infoBoxBg = isDark ? const Color(0xFF141916) : const Color(0xFFEDF7F1);
    final infoBoxBorder = isDark ? const Color(0xFF28332C) : WarnaAplikasi.greenPill;
    final dividerColor = isDark ? const Color(0xFF28332C) : const Color(0xFFDCECE1);
    final valueColor = isDark ? const Color(0xFFF1F5F2) : const Color(0xFF15261B);
    final accentGreen = isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary;

    final weightStr = _formatNumber(item.weightKg);
    final tonStr = item.weightTon.toStringAsFixed(2).replaceAll('.', ',');

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: dialogBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Stack(
        children: [
          // Close button ✕ at top right
          Positioned(
            top: 14,
            right: 14,
            child: InkWell(
              onTap: onBackToList,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: subColor,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top checkmark icon
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF243328) : const Color(0xFFE2F4E7),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFF388E52),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  'Data Panen Berhasil Disimpan!',
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Subtitle
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 12,
                      color: subColor,
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(text: 'Pencatatan hasil panen '),
                      TextSpan(
                        text: '${item.title} ($weightStr Kg)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const TextSpan(
                        text:
                            ' telah tersimpan di sistem Lumbung Hasil Tani dan diteruskan ke Poktan untuk verifikasi.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Info Box Container
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: infoBoxBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: infoBoxBorder,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Row 1: Komoditas
                      _buildInfoRow(
                        context: context,
                        icon: Icons.eco_outlined,
                        label: 'Komoditas',
                        valueWidget: Text(
                          item.displayKomoditas,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: valueColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      Divider(color: dividerColor, height: 16),

                      // Row 2: Total Bobot
                      _buildInfoRow(
                        context: context,
                        icon: Icons.hourglass_bottom_rounded,
                        label: 'Total Bobot',
                        valueWidget: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$weightStr Kg ',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: accentGreen,
                                ),
                              ),
                              TextSpan(
                                text: '($tonStr Ton)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: subColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(color: dividerColor, height: 16),

                      // Row 3: Petak Lahan
                      _buildInfoRow(
                        context: context,
                        icon: Icons.location_on_outlined,
                        label: 'Petak Lahan',
                        valueWidget: Text(
                          item.location.contains('Petak')
                              ? '${item.location.replaceAll('Petak ', '')} Blok A'
                              : item.location,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: valueColor,
                          ),
                        ),
                      ),
                      Divider(color: dividerColor, height: 16),

                      // Row 4: Status
                      _buildInfoRow(
                        context: context,
                        icon: Icons.hourglass_top_rounded,
                        label: 'Status',
                        valueWidget: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF243328) : const Color(0xFFDEEFE4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '● ',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: accentGreen,
                                ),
                              ),
                              Text(
                                'Menunggu Validasi Poktan',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: accentGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Primary Button: Lihat Detail Panen →
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: onViewDetail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: WarnaAplikasi.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Lihat Detail Panen',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Button: Cetak / Unduh Bukti PDF
                InkWell(
                  onTap: onDownloadPdf,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: accentGreen, width: 1.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 14,
                            color: accentGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Cetak / Unduh Bukti PDF',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: accentGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // Text Button: Kembali ke Daftar Panen
                TextButton(
                  onPressed: onBackToList,
                  child: Text(
                    'Kembali ke Daftar Panen',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: subColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Widget valueWidget,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rowColor = isDark ? const Color(0xFFA0B3A6) : const Color(0xFF556C5E);
    return Row(
      children: [
        Icon(icon, size: 15, color: rowColor),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: rowColor,
          ),
        ),
        const Spacer(),
        valueWidget,
      ],
    );
  }
}

