import 'package:flutter/material.dart';
import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:pawon_mobile/core/widgets/pawon_form_header.dart';
import 'package:pawon_mobile/features/keuangan/models/rekap_keuangan_model.dart';
import 'package:pawon_mobile/features/keuangan/screens/layar_stok_saprotan.dart';
import 'package:pawon_mobile/features/keuangan/services/keuangan_api_service.dart';
import 'package:pawon_mobile/features/lahan/models/item_lahan.dart';
import 'package:pawon_mobile/features/lahan/models/item_siklus_tanam.dart';
import 'package:pawon_mobile/features/lahan/services/lahan_api_service.dart';

class LayarRekapKeuangan extends StatefulWidget {
  const LayarRekapKeuangan({super.key});

  @override
  State<LayarRekapKeuangan> createState() => _LayarRekapKeuanganState();
}

class _LayarRekapKeuanganState extends State<LayarRekapKeuangan> {
  final KeuanganApiService _api = KeuanganApiService();
  final LahanApiService _lahanApi = LahanApiService();

  RekapKeuanganModel? _rekap;
  List<ItemLahan> _lahanList = [];
  List<ItemSiklusTanam> _siklusList = [];
  String? _selectedLahanId;
  String? _selectedSiklusId;
  DateTimeRange? _dateRange;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initLoad();
  }

  Future<void> _initLoad() async {
    try {
      final lahanRes = await _lahanApi.getLahanList();
      if (mounted && lahanRes.success && lahanRes.data != null) {
        _lahanList = lahanRes.data!;
      }
    } catch (_) {}
    await _loadRekap();
  }

  String _formatIso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadSiklusForLahan(String? lahanId) async {
    if (lahanId == null || lahanId.isEmpty) {
      setState(() {
        _siklusList = [];
        _selectedSiklusId = null;
      });
      return;
    }
    try {
      final res = await _lahanApi.getRiwayatSiklus(lahanId);
      if (!mounted) return;
      setState(() {
        _siklusList = res.success && res.data != null ? res.data! : [];
        _selectedSiklusId = null;
      });
    } catch (_) {}
  }

  Future<void> _pickDateRange() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _dateRange,
      builder: (ctx, child) => Theme(
        data: isDark
            ? ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(primary: WarnaAplikasi.primary, surface: Color(0xFF1D2420)),
              )
            : ThemeData.light().copyWith(
                colorScheme: const ColorScheme.light(primary: WarnaAplikasi.primary),
              ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      _loadRekap();
    }
  }

  Future<void> _loadRekap() async {
    setState(() => _isLoading = true);
    try {
      final res = await _api.getRekapKeuangan(
        idLahan: _selectedLahanId,
        idSiklus: _selectedSiklusId,
        tanggalMulai: _dateRange != null ? _formatIso(_dateRange!.start) : null,
        tanggalSelesai: _dateRange != null ? _formatIso(_dateRange!.end) : null,
      );
      if (!mounted) return;
      setState(() {
        if (res.success && res.data != null) _rekap = res.data;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRp(double val) {
    final neg = val < 0;
    final s = val.abs().round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${neg ? '-' : ''}Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = WarnaAplikasi.getBackgroundColor(context);
    final cardBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.borderField;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;

    final rekap = _rekap;
    final isUntung = (rekap?.labaRugiBersih ?? 0) >= 0;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const PawonFormHeader(
              title: 'Rekap Keuangan',
              subtitle: 'Ringkasan pemasukan penjualan & biaya terpakai',
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadRekap,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: WarnaAplikasi.primary))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                        children: [
                          if (_lahanList.isNotEmpty) ...[
                            DropdownButtonFormField<String?>(
                              initialValue: _selectedLahanId,
                              dropdownColor: cardBg,
                              style: TextStyle(color: titleColor, fontSize: 13),
                              decoration: InputDecoration(
                                labelText: 'Filter Petak Lahan',
                                filled: true,
                                fillColor: cardBg,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              ),
                              items: [
                                const DropdownMenuItem<String?>(value: null, child: Text('Semua Lahan')),
                                ..._lahanList.map((l) => DropdownMenuItem<String?>(value: l.id, child: Text(l.nama))),
                              ],
                              onChanged: (v) async {
                                setState(() {
                                  _selectedLahanId = v;
                                  _selectedSiklusId = null;
                                });
                                await _loadSiklusForLahan(v);
                                _loadRekap();
                              },
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (_siklusList.isNotEmpty) ...[
                            DropdownButtonFormField<String?>(
                              initialValue: _selectedSiklusId,
                              dropdownColor: cardBg,
                              style: TextStyle(color: titleColor, fontSize: 13),
                              decoration: InputDecoration(
                                labelText: 'Filter Siklus Tanam',
                                filled: true,
                                fillColor: cardBg,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              ),
                              items: [
                                const DropdownMenuItem<String?>(value: null, child: Text('Semua Siklus di Lahan Ini')),
                                ..._siklusList.map((s) => DropdownMenuItem<String?>(
                                      value: s.idSiklus,
                                      child: Text('${s.komoditasNama} (${s.tanggalMulai})'),
                                    )),
                              ],
                              onChanged: (v) {
                                setState(() => _selectedSiklusId = v);
                                _loadRekap();
                              },
                            ),
                            const SizedBox(height: 10),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickDateRange,
                                  icon: const Icon(Icons.date_range_rounded, size: 18),
                                  label: Text(
                                    _dateRange == null
                                        ? 'Semua Periode Tanggal'
                                        : '${_formatIso(_dateRange!.start)} s/d ${_formatIso(_dateRange!.end)}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: cardBg,
                                    foregroundColor: titleColor,
                                    side: BorderSide(color: borderColor),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                ),
                              ),
                              if (_dateRange != null) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () {
                                    setState(() => _dateRange = null);
                                    _loadRekap();
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                  tooltip: 'Reset Periode',
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isUntung
                                    ? const [WarnaAplikasi.primary, WarnaAplikasi.primaryDark]
                                    : const [Color(0xFFB45309), Color(0xFF78350F)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isUntung ? 'Keuntungan Bersih (Surplus)' : 'Selisih Bersih (Defisit)',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatRp(rekap?.labaRugiBersih ?? 0),
                                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('Pemasukan Penjualan', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                          Text(_formatRp(rekap?.totalPemasukan ?? 0), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('Pengeluaran Terpakai', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                          Text(_formatRp(rekap?.totalPengeluaran ?? 0), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Rincian Pengeluaran Terpakai', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: titleColor)),
                                const SizedBox(height: 12),
                                _buildRow('Pupuk (Pemakaian Stok/Aktivitas)', rekap?.rincianPengeluaran['pupuk'] ?? 0, titleColor, subColor),
                                _buildRow('Bibit / Tanam', rekap?.rincianPengeluaran['bibit'] ?? 0, titleColor, subColor),
                                _buildRow('Obat / Penyemprotan', rekap?.rincianPengeluaran['obat'] ?? 0, titleColor, subColor),
                                _buildRow('Biaya Petik / Pemanenan', rekap?.rincianPengeluaran['biaya_petik'] ?? 0, titleColor, subColor),
                                _buildRow('Operasional Lainnya', rekap?.rincianPengeluaran['lainnya'] ?? 0, titleColor, subColor),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Gudang Stok Saprotan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: titleColor)),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => const LayarStokSaprotan()))
                                            .then((_) => _loadRekap());
                                      },
                                      child: const Text('Kelola Stok'),
                                    ),
                                  ],
                                ),
                                _buildRow('Total Belanja Saprotan', rekap?.totalBelanjaSaprotan ?? 0, titleColor, subColor),
                                _buildRow('Nilai Sisa Stok Tersimpan', rekap?.nilaiStokTersisa ?? 0, titleColor, subColor),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, double value, Color titleColor, Color subColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 12.5, color: subColor))),
          Text(_formatRp(value), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: titleColor)),
        ],
      ),
    );
  }
}
