import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:flutter/material.dart';
import 'package:pawon_mobile/features/aktivitas/models/item_aktivitas_tanam.dart';

class DeleteActivityDialog extends StatelessWidget {
  final PlantActivityItem item;
  final VoidCallback onConfirmDelete;

  const DeleteActivityDialog({
    super.key,
    required this.item,
    required this.onConfirmDelete,
  });

  static Future<bool?> show(
    BuildContext context, {
    required PlantActivityItem item,
    required VoidCallback onConfirmDelete,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => DeleteActivityDialog(
        item: item,
        onConfirmDelete: onConfirmDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textDarkGreenMedium;
    final warnBg = isDark ? const Color(0xFF2E1C1C) : WarnaAplikasi.errorRedBg;
    final warnBorder = isDark ? const Color(0xFF5C2828) : WarnaAplikasi.errorRedBorder;
    final warnText = isDark ? const Color(0xFFFCA5A5) : WarnaAplikasi.errorRedBright;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.errorRedBgLight;

    return Dialog(
      backgroundColor: dialogBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Close Button
            Align(
              alignment: Alignment.topRight,
              child: InkWell(
                onTap: () => Navigator.pop(context, false),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF28332C) : WarnaAplikasi.bgPaleGreen,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: subColor,
                  ),
                ),
              ),
            ),

            // Red Trash Icon Circle
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: warnBg,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: isDark ? const Color(0xFFF87171) : WarnaAplikasi.errorRedDark,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Title
            Text(
              'Hapus Catatan Aktivitas Ini?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  fontSize: 12.5,
                  color: subColor,
                  height: 1.45,
                ),
                children: [
                  const TextSpan(text: 'Apakah Anda yakin ingin menghapus catatan aktivitas '),
                  TextSpan(
                    text: '${item.title} - ${item.cropName} (${item.date})',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const TextSpan(text: '? Tindakan ini tidak dapat dibatalkan.'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Warning Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warnBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: warnBorder,
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: isDark ? const Color(0xFFF87171) : WarnaAplikasi.errorRedDark,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Data riwayat ${item.title.toLowerCase()}, catatan kondisi lapangan, dan foto dokumentasi pada petak ${item.location} akan terhapus secara permanen.',
                      style: TextStyle(
                        fontSize: 11,
                        color: warnText,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context, true);
                  onConfirmDelete();
                },
                icon: const Icon(Icons.delete_rounded, size: 18),
                label: const Text(
                  'Ya, Hapus Aktivitas',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: WarnaAplikasi.errorRedDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: subColor,
                  side: BorderSide(
                    color: borderColor,
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Batal / Kembali',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

