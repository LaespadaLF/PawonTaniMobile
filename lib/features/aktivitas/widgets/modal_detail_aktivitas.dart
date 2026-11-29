import 'package:flutter/material.dart';
import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:pawon_mobile/features/aktivitas/models/item_aktivitas_tanam.dart';

/// Modal bottom sheet untuk menampilkan detail informasi aktivitas tanam.
/// Mendukung mode [readOnly] (misalnya dari Detail Lahan) maupun mode aksi
/// edit/hapus (dari halaman Aktivitas).
class ModalDetailAktivitas extends StatelessWidget {
  final PlantActivityItem item;
  final bool readOnly;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ModalDetailAktivitas({
    super.key,
    required this.item,
    this.readOnly = false,
    this.onEdit,
    this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    required PlantActivityItem item,
    bool readOnly = false,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ModalDetailAktivitas(
        item: item,
        readOnly: readOnly,
        onEdit: onEdit,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxBg = isDark ? const Color(0xFF141916) : WarnaAplikasi.bgInput;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.borderPale;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subtitleColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGrayGreen;
    final textColor = isDark ? const Color(0xFFE2E9E4) : WarnaAplikasi.textGrayDark;

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF3B4A40) : WarnaAplikasi.outlineGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: item.condition == PlantCondition.sehat
                          ? (isDark ? const Color(0xFF283A2E) : WarnaAplikasi.bgSuccessLight)
                          : (isDark ? const Color(0xFF3E2E18) : WarnaAplikasi.statusTempoBg),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.condition.badgeText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: item.condition == PlantCondition.sehat
                            ? (isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary)
                            : (isDark ? Colors.amber.shade300 : WarnaAplikasi.warningOrange),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.cropName.isNotEmpty
                    ? item.cropName
                    : (item.location.isNotEmpty ? item.location : item.category.label),
                style: TextStyle(
                  fontSize: 13,
                  color: subtitleColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: boxBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(context, Icons.category_outlined, 'Kategori', item.category.label),
                    const SizedBox(height: 10),
                    _buildDetailRow(context, Icons.calendar_today_outlined, 'Tanggal', item.date),
                    const SizedBox(height: 10),
                    _buildDetailRow(
                      context,
                      Icons.access_time_rounded,
                      'Waktu Pelaksanaan',
                      item.time.isNotEmpty ? item.time : '-',
                    ),
                    if (item.location.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildDetailRow(context, Icons.holiday_village_outlined, 'Petak Lahan', item.location),
                    ],
                    if (item.blockArea.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildDetailRow(context, Icons.crop_free_rounded, 'Luas & Komoditas', item.blockArea),
                    ],
                    if (item.namaSaprotan != null && item.namaSaprotan!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildDetailRow(
                        context,
                        Icons.inventory_2_outlined,
                        'Bahan Terpakai',
                        '${item.namaSaprotan} (${item.jumlahPakai ?? 0} ${item.satuanSaprotan ?? ''})'.trim(),
                      ),
                    ],
                    if (item.biaya != null && item.biaya! > 0) ...[
                      const SizedBox(height: 10),
                      _buildDetailRow(
                        context,
                        Icons.payments_outlined,
                        'Biaya Aktivitas',
                        'Rp ${item.biaya!.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Catatan Kegiatan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.notes.isNotEmpty ? item.notes : 'Tidak ada catatan tambahan.',
                style: TextStyle(
                  fontSize: 13,
                  color: textColor,
                  height: 1.4,
                ),
              ),
              if (item.photos.isNotEmpty || (item.imageUrl != null && item.imageUrl!.isNotEmpty)) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dokumentasi Foto',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    if (item.photos.length > 1)
                      Text(
                        '${item.photos.length} Foto',
                        style: TextStyle(
                          fontSize: 12,
                          color: subtitleColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (item.photos.length > 1)
                  SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: item.photos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, idx) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            item.photos[idx],
                            height: 180,
                            width: 240,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 180,
                              width: 240,
                              color: isDark ? const Color(0xFF283A2E) : Colors.grey.shade200,
                              child: const Center(child: Icon(Icons.broken_image, size: 36)),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      item.imageUrl ?? item.photos.first,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
              ],
              if (!readOnly && (onDelete != null || onEdit != null)) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (onDelete != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            onDelete?.call();
                          },
                          icon: const Icon(Icons.delete_outline, size: 16, color: WarnaAplikasi.errorRedBright),
                          label: const Text('Hapus', style: TextStyle(color: WarnaAplikasi.errorRedBright)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFCA5A5)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    if (onDelete != null && onEdit != null) const SizedBox(width: 12),
                    if (onEdit != null)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            onEdit?.call();
                          },
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: WarnaAplikasi.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Tutup',
                      style: TextStyle(color: titleColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, size: 16, color: isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGrayGreen,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}
