import 'package:flutter/material.dart';
import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:pawon_mobile/core/utils/currency_input_formatter.dart';
import 'package:pawon_mobile/core/widgets/pawon_form_header.dart';
import 'package:pawon_mobile/features/panen/models/item_panen.dart';
import 'package:pawon_mobile/features/penjualan/models/item_produk_saya.dart';
import 'package:pawon_mobile/features/penjualan/services/marketplace_penjualan_api_service.dart';

class RecordSaleScreen extends StatefulWidget {
  final ItemProdukSaya? sourceProduct;
  final HarvestItem? initialHarvest;

  const RecordSaleScreen({super.key, this.sourceProduct, this.initialHarvest});

  @override
  State<RecordSaleScreen> createState() => _RecordSaleScreenState();
}

class _RecordSaleScreenState extends State<RecordSaleScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _namaProdukController;
  late TextEditingController _volumeController;
  late TextEditingController _hargaSatuanController;
  late TextEditingController _namaPembeliController;
  late TextEditingController _teleponPembeliController;
  late TextEditingController _nominalDpController;
  late TextEditingController _catatanController;

  DateTime _saleDate = DateTime.now();
  String _tipePembayaran = 'lunas'; // 'lunas' | 'dp'
  String _metodePembayaran = 'transfer_bri';
  bool _isLoading = false;

  final _apiService = MarketplacePenjualanApiService();

  List<ItemProdukSaya> _produkList = [];
  ItemProdukSaya? _selectedProduct;
  bool _isLoadingProduk = false;

  ItemProdukSaya? get _activeProduct => widget.sourceProduct ?? _selectedProduct;

  @override
  void initState() {
    super.initState();
    final p = widget.sourceProduct;

    _namaProdukController = TextEditingController(
      text: p?.namaProduk ?? '',
    );
    _volumeController = TextEditingController(
      text: p != null ? '10' : '',
    );
    _hargaSatuanController = TextEditingController(
      text: p != null ? CurrencyInputFormatter.format(p.harga) : '',
    );
    _namaPembeliController = TextEditingController(text: 'Pelanggan WhatsApp');
    _teleponPembeliController = TextEditingController();
    _nominalDpController = TextEditingController();
    _catatanController = TextEditingController();

    if (widget.sourceProduct == null) {
      _fetchProdukList();
    }
  }

  Future<void> _fetchProdukList() async {
    setState(() => _isLoadingProduk = true);
    try {
      final res = await _apiService.getProdukSayaList();
      final list = (res.data ?? <ItemProdukSaya>[])
          .where((p) => p.stokTersedia > 0 && p.status != 'diarsipkan' && p.status != 'tidak_aktif')
          .toList();
      if (mounted) {
        setState(() {
          _produkList = list;
          _isLoadingProduk = false;
          if (_selectedProduct == null && _produkList.isNotEmpty) {
            _onSelectProduct(_produkList.first);
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _produkList = <ItemProdukSaya>[];
          _isLoadingProduk = false;
        });
      }
    }
  }

  void _onSelectProduct(ItemProdukSaya p) {
    setState(() {
      _selectedProduct = p;
      _namaProdukController.text = p.namaProduk;
      if (p.stokTersedia > 0) {
        _volumeController.text = p.stokTersedia >= 10 ? '10' : p.stokTersedia.toStringAsFixed(0);
      }
      if (p.harga > 0) {
        _hargaSatuanController.text = CurrencyInputFormatter.format(p.harga);
      }
    });
  }

  @override
  void dispose() {
    _namaProdukController.dispose();
    _volumeController.dispose();
    _hargaSatuanController.dispose();
    _namaPembeliController.dispose();
    _teleponPembeliController.dispose();
    _nominalDpController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  double get _volume => double.tryParse(_volumeController.text.trim()) ?? 0;
  double get _hargaSatuan => CurrencyInputFormatter.parse(_hargaSatuanController.text);
  double get _totalHarga => _volume * _hargaSatuan;
  double get _nominalDp => CurrencyInputFormatter.parse(_nominalDpController.text);
  double get _sisaDp => _tipePembayaran == 'dp' ? (_totalHarga - _nominalDp) : 0;

  String _formatRupiah(num val) {
    final s = val.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  Future<void> _submitPenjualan() async {
    if (!_formKey.currentState!.validate()) return;

    final prod = _activeProduct;
    if (prod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih produk dari Marketplace terlebih dahulu. Tambahkan produk jika belum tersedia.'),
          backgroundColor: WarnaAplikasi.errorRedDark,
        ),
      );
      return;
    }

    if (_volume > prod.stokTersedia) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Jumlah penjualan melebihi stok tersedia (${prod.stokTersedia} ${prod.satuan})!'),
          backgroundColor: WarnaAplikasi.errorRedDark,
        ),
      );
      return;
    }

    if (_tipePembayaran == 'dp') {
      if (_nominalDp <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nominal DP harus lebih dari Rp 0!'),
            backgroundColor: WarnaAplikasi.errorRedDark,
          ),
        );
        return;
      }
      if (_nominalDp >= _totalHarga) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nominal DP mencapai total harga. Silakan pilih status Bayar Lunas!'),
            backgroundColor: WarnaAplikasi.warningOrange,
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final payload = <String, dynamic>{
        'id_produk': prod.idProduk,
        if (prod.idKomoditas != null) 'id_komoditas': prod.idKomoditas,
        if (prod.idPanen != null) 'id_panen': prod.idPanen,
        'nama_produk': _namaProdukController.text.trim(),
        'nama_pembeli': _namaPembeliController.text.trim(),
        'no_telepon_pembeli': _teleponPembeliController.text.trim().isNotEmpty ? _teleponPembeliController.text.trim() : null,
        'jumlah': _volume,
        'satuan': prod.satuan,
        'harga_satuan': _hargaSatuan,
        'nominal_dibayar': _tipePembayaran == 'lunas' ? _totalHarga : _nominalDp,
        'status_pembayaran': _tipePembayaran == 'lunas' ? 'lunas' : 'dp',
        'tanggal_transaksi': "${_saleDate.year.toString().padLeft(4, '0')}-${_saleDate.month.toString().padLeft(2, '0')}-${_saleDate.day.toString().padLeft(2, '0')}",
        'metode_pembayaran': _metodePembayaran,
        'catatan': _catatanController.text.trim().isNotEmpty ? _catatanController.text.trim() : null,
      };

      final res = await _apiService.catatPenjualan(payload);

      if (res.success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_tipePembayaran == 'lunas'
                  ? 'Penjualan Lunas berhasil dicatat! Stok fisik telah diperbarui.'
                  : 'Penjualan DP berhasil dicatat! Stok ditahan untuk komitmen pesanan.'),
              backgroundColor: WarnaAplikasi.primary,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        throw Exception(res.message);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mencatat penjualan: $e'),
            backgroundColor: WarnaAplikasi.errorRedDark,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WarnaAplikasi.getBackgroundColor(context),
      body: SafeArea(
        child: Column(
          children: [
            PawonFormHeader(
              title: widget.sourceProduct != null ? 'Catat Penjualan Produk' : 'Catat Penjualan',
              subtitle: 'Pembukuan transaksi hasil panen dan pembaruan stok',
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (widget.sourceProduct != null) _buildProductBanner(),
                      const SizedBox(height: 14),
                      _buildTransactionDetailsCard(),
                      const SizedBox(height: 14),
                      _buildPaymentSectionCard(),
                      const SizedBox(height: 14),
                      _buildBuyerDetailsCard(),
                      const SizedBox(height: 20),
                      _buildSubmitButton(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductBanner() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = widget.sourceProduct!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1D2420) : WarnaAplikasi.greenLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? const Color(0xFF28332C) : WarnaAplikasi.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF283A2E) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? const Color(0xFF28332C) : WarnaAplikasi.border),
            ),
            child: const Center(child: Text('🌾', style: TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.namaProduk,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Stok Tersedia: ${p.stokTersedia} ${p.satuan} &bull; Harga Listing: ${p.hargaFormatted}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textMedium,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionDetailsCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.border;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark;
    final labelColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark;
    final summaryBoxBg = isDark ? const Color(0xFF141916) : WarnaAplikasi.bgPaleGreen;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Komoditas & Volume',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor),
          ),
          const SizedBox(height: 14),

          // Pilihan Produk Marketplace Sumber (Jika tidak dibuka langsung dari kartu produk)
          if (widget.sourceProduct == null) ...[
            Text('Sumber Produk Marketplace *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
            const SizedBox(height: 6),
            InkWell(
              onTap: _showProductPicker,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF141916) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: WarnaAplikasi.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.storefront_rounded, size: 18, color: WarnaAplikasi.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedProduct != null
                                ? _selectedProduct!.namaProduk
                                : (_isLoadingProduk ? 'Memuat daftar produk...' : 'Pilih produk dari Marketplace'),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedProduct != null
                                ? 'Stok tersedia: ${_selectedProduct!.stokTersedia} ${_selectedProduct!.satuan} • ${_selectedProduct!.hargaFormatted}'
                                : (_produkList.isEmpty && !_isLoadingProduk
                                    ? 'Belum ada produk berstok. Tambahkan di Tambah Produk dulu.'
                                    : 'Pilih produk marketplace yang akan dijual'),
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded, color: WarnaAplikasi.textMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Nama Produk / Snapshot
          Text('Nama Produk / Komoditas *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _namaProdukController,
            style: TextStyle(color: titleColor),
            decoration: _inputDecoration(hint: 'Nama produk hasil panen', isDark: isDark),
            validator: (v) => v == null || v.trim().isEmpty ? 'Nama produk wajib diisi' : null,
          ),
          const SizedBox(height: 14),

          // Volume & Harga
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Volume (${widget.sourceProduct?.satuan ?? 'Kg'}) *',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _volumeController,
                      style: TextStyle(color: titleColor),
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration(hint: '0', isDark: isDark),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final val = double.tryParse(v ?? '');
                        if (val == null || val <= 0) return 'Volume > 0';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Harga Aktual (Rp) *',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _hargaSatuanController,
                      style: TextStyle(color: titleColor),
                      keyboardType: TextInputType.number,
                      inputFormatters: [CurrencyInputFormatter()],
                      decoration: _inputDecoration(hint: '0', prefixText: 'Rp ', isDark: isDark),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final val = CurrencyInputFormatter.parse(v ?? '');
                        if (val <= 0) return 'Harga > 0';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Total Ringkasan Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: summaryBoxBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Nilai Transaksi:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: titleColor),
                ),
                Text(
                  _formatRupiah(_totalHarga),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSectionCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.border;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark;
    final labelColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skema Pembayaran',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor),
          ),
          const SizedBox(height: 12),

          // Toggle Lunas vs DP
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tipePembayaran = 'lunas'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _tipePembayaran == 'lunas'
                          ? (isDark ? const Color(0xFF283A2E) : WarnaAplikasi.statusLunasBg)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _tipePembayaran == 'lunas'
                            ? (isDark ? const Color(0xFF81C784) : WarnaAplikasi.statusLunasText)
                            : borderColor,
                      ),
                    ),
                    child: Text(
                      'Bayar Lunas',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: _tipePembayaran == 'lunas' ? FontWeight.w700 : FontWeight.w500,
                        color: _tipePembayaran == 'lunas'
                            ? (isDark ? const Color(0xFF81C784) : WarnaAplikasi.statusLunasText)
                            : (isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tipePembayaran = 'dp'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _tipePembayaran == 'dp'
                          ? (isDark ? const Color(0xFF332B1A) : WarnaAplikasi.statusUangMukaBg)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _tipePembayaran == 'dp'
                            ? (isDark ? Colors.amberAccent : WarnaAplikasi.statusUangMukaText)
                            : borderColor,
                      ),
                    ),
                    child: Text(
                      'Uang Muka (DP)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: _tipePembayaran == 'dp' ? FontWeight.w700 : FontWeight.w500,
                        color: _tipePembayaran == 'dp'
                            ? (isDark ? Colors.amberAccent : WarnaAplikasi.statusUangMukaText)
                            : (isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_tipePembayaran == 'dp') ...[
            Text('Nominal DP Diterima (Rp) *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nominalDpController,
              style: TextStyle(color: titleColor),
              keyboardType: TextInputType.number,
              inputFormatters: [CurrencyInputFormatter()],
              decoration: _inputDecoration(hint: 'Misal: 500.000', prefixText: 'Rp ', isDark: isDark),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if (_tipePembayaran == 'dp') {
                  final val = CurrencyInputFormatter.parse(v ?? '');
                  if (val <= 0) return 'DP harus > 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),

            // Sisa Pembayaran Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF332515) : WarnaAplikasi.warningOrangeBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: (isDark ? Colors.orangeAccent : WarnaAplikasi.warningOrange).withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Sisa Tagihan Pelunasan:', style: TextStyle(fontSize: 12, color: isDark ? Colors.orangeAccent : WarnaAplikasi.warningOrange, fontWeight: FontWeight.w600)),
                  Text(_formatRupiah(_sisaDp > 0 ? _sisaDp : 0), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.orangeAccent : WarnaAplikasi.warningOrange)),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Metode Pembayaran
          Text('Metode Penerimaan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _metodePembayaran,
            dropdownColor: isDark ? const Color(0xFF1D2420) : Colors.white,
            style: TextStyle(color: titleColor, fontSize: 13),
            decoration: _inputDecoration(hint: 'Metode', isDark: isDark),
            items: const [
              DropdownMenuItem(value: 'transfer_bri', child: Text('Transfer Bank BRI')),
              DropdownMenuItem(value: 'transfer_bank_lain', child: Text('Transfer Bank Lain')),
              DropdownMenuItem(value: 'tunai', child: Text('Tunai Langsung')),
              DropdownMenuItem(value: 'kas_poktan', child: Text('Melalui Kas Poktan')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _metodePembayaran = val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBuyerDetailsCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.border;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark;
    final labelColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Pembeli & Catatan',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor),
          ),
          const SizedBox(height: 14),

          Text('Nama Pembeli / Mitra *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _namaPembeliController,
            style: TextStyle(color: titleColor),
            decoration: _inputDecoration(hint: 'Nama pembeli / pedagang / koperasi', isDark: isDark),
            validator: (v) => v == null || v.trim().isEmpty ? 'Nama pembeli wajib diisi' : null,
          ),
          const SizedBox(height: 12),

          Text('No. WhatsApp Pembeli (Opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _teleponPembeliController,
            style: TextStyle(color: titleColor),
            keyboardType: TextInputType.phone,
            decoration: _inputDecoration(hint: '0812xxxxxxxx', isDark: isDark),
          ),
          const SizedBox(height: 12),

          Text('Catatan Transaksi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: labelColor)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _catatanController,
            style: TextStyle(color: titleColor),
            maxLines: 2,
            decoration: _inputDecoration(hint: 'Contoh: Diambil hari Rabu, timbangan petak B...', isDark: isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitPenjualan,
        style: ElevatedButton.styleFrom(
          backgroundColor: WarnaAplikasi.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: WarnaAplikasi.primary.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
              )
            : const Text(
                'Simpan Catatan Penjualan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }

  void _showProductPicker() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark;
    final subtitleColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textMedium;

    showModalBottomSheet(
      context: context,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF3B4A40) : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Pilih Produk Marketplace',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: titleColor),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: WarnaAplikasi.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Stok Tersedia',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: WarnaAplikasi.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_produkList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Belum ada produk berstok di Marketplace.\nSilakan tambahkan produk dari catatan panen terlebih dahulu.',
                        style: TextStyle(fontSize: 13, color: subtitleColor),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _produkList.length,
                      itemBuilder: (ctx, idx) {
                        final prod = _produkList[idx];
                        final isSelected = _selectedProduct?.idProduk == prod.idProduk;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF283A2E) : WarnaAplikasi.greenLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.storefront_rounded, color: WarnaAplikasi.primary),
                          ),
                          title: Text(
                            prod.namaProduk,
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: titleColor),
                          ),
                          subtitle: Text(
                            'Stok: ${prod.stokTersedia} ${prod.satuan} • ${prod.hargaFormatted}',
                            style: TextStyle(fontSize: 11.5, color: subtitleColor),
                          ),
                          trailing: isSelected ? const Icon(Icons.check_circle, color: WarnaAplikasi.primary) : null,
                          onTap: () {
                            _onSelectProduct(prod);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration({required String hint, String? prefixText, bool isDark = false}) {
    final borderSide = BorderSide(color: isDark ? const Color(0xFF28332C) : WarnaAplikasi.border);
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      prefixStyle: TextStyle(color: isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.textDark, fontWeight: FontWeight.w600),
      hintStyle: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF6B7F73) : WarnaAplikasi.textGrayLight),
      filled: true,
      fillColor: isDark ? const Color(0xFF141916) : WarnaAplikasi.bgInput,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: borderSide,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: borderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: WarnaAplikasi.errorRedDark),
      ),
    );
  }
}
