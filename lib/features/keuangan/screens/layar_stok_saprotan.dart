import 'package:flutter/material.dart';
import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:pawon_mobile/core/widgets/pawon_form_header.dart';
import 'package:pawon_mobile/features/keuangan/models/saprotan_model.dart';
import 'package:pawon_mobile/features/keuangan/services/keuangan_api_service.dart';

class LayarStokSaprotan extends StatefulWidget {
  const LayarStokSaprotan({super.key});

  @override
  State<LayarStokSaprotan> createState() => _LayarStokSaprotanState();
}

class _LayarStokSaprotanState extends State<LayarStokSaprotan> {
  final KeuanganApiService _api = KeuanganApiService();
  SaprotanOverview? _overview;
  bool _isLoading = true;
  String _selectedKategori = 'semua';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final res = await _api.getSaprotanOverview(
        kategori: _selectedKategori == 'semua' ? null : _selectedKategori,
      );
      if (!mounted) return;
      if (res.success && res.data != null) {
        setState(() {
          _overview = res.data;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRp(double val) {
    final s = val.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  Future<void> _openCatatPembelianModal({StokSaprotanItem? existing}) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;
    final inputFill = isDark ? const Color(0xFF141916) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.borderField;

    final namaCtrl = TextEditingController(text: existing?.namaBarang ?? '');
    final jumlahCtrl = TextEditingController();
    final totalHargaCtrl = TextEditingController();
    final tokoCtrl = TextEditingController();
    String kategori = existing?.kategori ?? 'pupuk';
    String satuan = existing?.satuan ?? 'kg';
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing != null ? 'Tambah Stok: ${existing.namaBarang}' : 'Catat Pembelian Saprotan',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: titleColor),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pembelian akan menambah stok gudang dan menghitung harga rata-rata otomatis.',
                  style: TextStyle(fontSize: 11.5, color: subColor),
                ),
                const SizedBox(height: 16),
                if (existing == null) ...[
                  TextField(
                    controller: namaCtrl,
                    style: TextStyle(color: titleColor, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Nama Barang *',
                      hintText: 'Contoh: Pupuk Urea, Benih Inpari 32',
                      filled: true,
                      fillColor: inputFill,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: kategori,
                          dropdownColor: sheetBg,
                          style: TextStyle(color: titleColor, fontSize: 13),
                          decoration: InputDecoration(
                            labelText: 'Kategori',
                            filled: true,
                            fillColor: inputFill,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'pupuk', child: Text('Pupuk')),
                            DropdownMenuItem(value: 'bibit', child: Text('Bibit / Benih')),
                            DropdownMenuItem(value: 'obat', child: Text('Obat / Pestisida')),
                            DropdownMenuItem(value: 'lainnya', child: Text('Lainnya')),
                          ],
                          onChanged: (v) {
                            if (v != null) setModalState(() => kategori = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: satuan,
                          dropdownColor: sheetBg,
                          style: TextStyle(color: titleColor, fontSize: 13),
                          decoration: InputDecoration(
                            labelText: 'Satuan',
                            filled: true,
                            fillColor: inputFill,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'kg', child: Text('Kg')),
                            DropdownMenuItem(value: 'liter', child: Text('Liter')),
                            DropdownMenuItem(value: 'botol', child: Text('Botol')),
                            DropdownMenuItem(value: 'karung', child: Text('Karung')),
                            DropdownMenuItem(value: 'bungkus', child: Text('Bungkus')),
                            DropdownMenuItem(value: 'butir', child: Text('Butir')),
                            DropdownMenuItem(value: 'biji', child: Text('Biji')),
                          ],
                          onChanged: (v) {
                            if (v != null) setModalState(() => satuan = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: jumlahCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: TextStyle(color: titleColor, fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'Jumlah ($satuan) *',
                          hintText: 'Contoh: 50',
                          filled: true,
                          fillColor: inputFill,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: totalHargaCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: titleColor, fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'Total Bayar (Rp) *',
                          hintText: 'Contoh: 300000',
                          filled: true,
                          fillColor: inputFill,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tokoCtrl,
                  style: TextStyle(color: titleColor, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Toko / Kios (Opsional)',
                    filled: true,
                    fillColor: inputFill,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final jumlah = double.tryParse(jumlahCtrl.text.replaceAll(',', '.')) ?? 0;
                            final totalHarga = double.tryParse(totalHargaCtrl.text.replaceAll('.', '').replaceAll(',', '')) ?? -1;
                            if ((existing == null && namaCtrl.text.trim().isEmpty) || jumlah <= 0 || totalHarga < 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Lengkapi nama barang, jumlah (> 0), dan total harga.')),
                              );
                              return;
                            }
                            setModalState(() => isSaving = true);
                            final res = await _api.catatPembelianSaprotan({
                              if (existing != null) 'id_saprotan': existing.idSaprotan,
                              if (existing == null) 'nama_barang': namaCtrl.text.trim(),
                              if (existing == null) 'kategori': kategori,
                              if (existing == null) 'satuan': satuan,
                              'jumlah': jumlah,
                              'total_harga': totalHarga,
                              if (tokoCtrl.text.trim().isNotEmpty) 'toko_pemasok': tokoCtrl.text.trim(),
                            });
                            if (!mounted) return;
                            if (res.success) {
                              if (ctx.mounted) Navigator.pop(ctx);
                              _loadData();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Pembelian berhasil dicatat & stok bertambah.'), backgroundColor: WarnaAplikasi.primary),
                              );
                            } else {
                              setModalState(() => isSaving = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(res.message.isNotEmpty ? res.message : 'Gagal mencatat pembelian.')),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: WarnaAplikasi.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: isSaving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Simpan Pembelian', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = WarnaAplikasi.getBackgroundColor(context);
    final cardBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.borderField;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;

    final stokList = _overview?.stok ?? [];
    final riwayatList = _overview?.riwayatPembelian ?? [];

    return Scaffold(
      backgroundColor: bgColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCatatPembelianModal(),
        backgroundColor: WarnaAplikasi.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text('Beli Saprotan', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const PawonFormHeader(
              title: 'Stok Saprotan',
              subtitle: 'Gudang pupuk, bibit, obat & riwayat pembelian',
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadData,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: WarnaAplikasi.primary))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [WarnaAplikasi.primary, WarnaAplikasi.primaryDark],
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Nilai Aset Stok Tersisa', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  _formatRp(_overview?.totalNilaiStok ?? 0),
                                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${stokList.length} jenis bahan tersedia untuk aktivitas tanam',
                                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: ['semua', 'pupuk', 'bibit', 'obat', 'lainnya'].map((k) {
                                final selected = _selectedKategori == k;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(k[0].toUpperCase() + k.substring(1)),
                                    selected: selected,
                                    onSelected: (_) {
                                      setState(() => _selectedKategori = k);
                                      _loadData();
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('Stok Tersedia', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: titleColor)),
                          const SizedBox(height: 8),
                          if (stokList.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                              ),
                              child: Text(
                                'Belum ada stok saprotan. Tekan "+ Beli Saprotan" untuk mencatat pembelian pupuk, bibit, atau obat.',
                                style: TextStyle(fontSize: 12.5, color: subColor),
                                textAlign: TextAlign.center,
                              ),
                            )
                          else
                            ...stokList.map((s) => Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(s.namaBarang, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor)),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${s.kategori.toUpperCase()} • Rata-rata ${_formatRp(s.hargaRataPerUnit)}/${s.satuan}',
                                              style: TextStyle(fontSize: 11, color: subColor),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '${s.stokTersedia.toStringAsFixed(1)} ${s.satuan}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () => _openCatatPembelianModal(existing: s),
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: const Size(50, 24),
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            child: const Text('+ Tambah Stok', style: TextStyle(fontSize: 11)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                )),
                          const SizedBox(height: 16),
                          Text('Riwayat Pembelian Terakhir', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: titleColor)),
                          const SizedBox(height: 8),
                          if (riwayatList.isEmpty)
                            Text('Belum ada riwayat pembelian.', style: TextStyle(fontSize: 12, color: subColor))
                          else
                            ...riwayatList.map((r) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('${r.namaBarang} (${r.jumlah} ${r.satuan})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: titleColor)),
                                            Text(
                                              '${r.tanggalBeli}${r.tokoPemasok != null && r.tokoPemasok!.isNotEmpty ? ' • ${r.tokoPemasok}' : ''}',
                                              style: TextStyle(fontSize: 11, color: subColor),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(_formatRp(r.totalHarga), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: titleColor)),
                                    ],
                                  ),
                                )),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
