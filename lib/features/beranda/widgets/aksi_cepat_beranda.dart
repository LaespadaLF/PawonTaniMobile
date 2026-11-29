import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:flutter/material.dart';

class HomeQuickActionsSection extends StatelessWidget {
  final VoidCallback? onAllTap;
  final VoidCallback? onTambahLahan;
  final VoidCallback? onCatatAktivitas;
  final VoidCallback? onCatatPanen;
  final VoidCallback? onPenjualan;
  final VoidCallback? onStokSaprotan;

  const HomeQuickActionsSection({
    super.key,
    this.onAllTap,
    this.onTambahLahan,
    this.onCatatAktivitas,
    this.onCatatPanen,
    this.onPenjualan,
    this.onStokSaprotan,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerColor = isDark ? Colors.white : WarnaAplikasi.primaryDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Aksi Cepat',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: headerColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onAllTap,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  'Semua aksi >',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: WarnaAplikasi.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Action Buttons Grid (Baris 1: 3 tombol, Baris 2: 2 tombol)
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                icon: Icons.spa_outlined,
                label: 'Tambah\nLahan',
                onTap: onTambahLahan,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.assignment_outlined,
                label: 'Catat\nAktivitas',
                onTap: onCatatAktivitas,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.agriculture_rounded,
                label: 'Catat\nPanen',
                onTap: onCatatPanen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                icon: Icons.storefront_outlined,
                label: 'Penjualan',
                onTap: onPenjualan,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.inventory_2_outlined,
                label: 'Stok\nSaprotan',
                onTap: onStokSaprotan,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E2820) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C3E32) : WarnaAplikasi.borderPale;
    final iconBoxBg = isDark ? const Color(0xFF283A2E) : WarnaAplikasi.bgPaleGreen2;
    final labelColor = isDark ? Colors.white : WarnaAplikasi.primaryDark;

    return Container(
      height: 104,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon pill
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBoxBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: 20,
                      color: isDark ? WarnaAplikasi.accentGreen : WarnaAplikasi.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Label
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                    height: 1.15,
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
