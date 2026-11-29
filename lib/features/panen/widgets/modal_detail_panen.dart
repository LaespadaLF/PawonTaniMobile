import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:flutter/material.dart';
import 'package:pawon_mobile/features/panen/models/item_panen.dart';
import 'package:pawon_mobile/core/widgets/ikon_tanaman_kustom.dart';

class HarvestDetailModal extends StatelessWidget {
  final HarvestItem item;
  final VoidCallback? onDelete;

  const HarvestDetailModal({
    super.key,
    required this.item,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;
    final dividerColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.borderPale;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF3B4A40) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CropIconWidget(cropType: item.cropType, size: 50),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(height: 1, color: dividerColor),
          const SizedBox(height: 16),
          _buildInfoRow(context, 'Status Verifikasi', _getStatusLabel(item.status), _getStatusColor(item.status)),
          _buildInfoRow(context, 'Lokasi & Lahan', '${item.location} (${item.blockArea})'),
          _buildInfoRow(context, 'Waktu Panen', '${item.date} • ${item.season}'),
          _buildInfoRow(context, 'Total Bobot', '${item.weightKg.toStringAsFixed(0)} Kg (${item.weightTon.toStringAsFixed(2)} Ton)'),
          _buildInfoRow(context, 'Metode Pemanenan', item.harvestMethod),
          _buildInfoRow(context, 'Mitra Penyerapan', 'Bulog & Pupuk Indonesia'),
          const SizedBox(height: 24),
          Row(
            children: [
              if (onDelete != null)
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onDelete!();
                  },
                  icon: const Icon(Icons.delete_outline, color: WarnaAplikasi.errorRedDark),
                  tooltip: 'Hapus',
                ),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Tutup Detail'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WarnaAplikasi.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, [Color? valueColor]) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textInfoLabel,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: valueColor ?? (isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(HarvestStatus status) {
    switch (status) {
      case HarvestStatus.menunggu:
        return 'Menunggu Verifikasi';
      case HarvestStatus.disetujui:
        return 'Disetujui Bulog';
      case HarvestStatus.ditolak:
        return 'Ditolak (Kadar air tinggi)';
    }
  }

  Color _getStatusColor(HarvestStatus status) {
    switch (status) {
      case HarvestStatus.menunggu:
        return WarnaAplikasi.warningOrange;
      case HarvestStatus.disetujui:
        return WarnaAplikasi.approvedGreen;
      case HarvestStatus.ditolak:
        return WarnaAplikasi.errorRedDark;
    }
  }
}

