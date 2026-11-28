import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:pawon_mobile/features/dokumen/models/item_dokumen_saya.dart';
import 'package:pawon_mobile/features/dokumen/services/dokumen_api_service.dart';

class LayarDokumenSaya extends StatefulWidget {
  const LayarDokumenSaya({super.key});

  @override
  State<LayarDokumenSaya> createState() => _LayarDokumenSayaState();
}

class _LayarDokumenSayaState extends State<LayarDokumenSaya> {
  final DokumenApiService _apiService = DokumenApiService();

  bool _isLoading = true;

  bool _ktpUploaded = false;
  bool _kkUploaded = false;
  int _totalSppt = 0;
  List<ItemIzinDokumen> _activePermissions = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final docRes = await _apiService.getDocumentsSummary();
    final permRes = await _apiService.getPermissions();

    if (!mounted) return;

    if (docRes.success && docRes.data != null) {
      final data = docRes.data!;
      final identitas = data['identitas'] is Map ? data['identitas'] as Map : {};
      final lands = data['lahan'] is List ? data['lahan'] as List : [];

      int spptCount = 0;
      for (final l in lands) {
        if (l is Map && l['sppt_documents'] is List) {
          spptCount += (l['sppt_documents'] as List).length;
        }
      }

      setState(() {
        _ktpUploaded = identitas['ktp'] != null;
        _kkUploaded = identitas['kk'] != null;
        _totalSppt = spptCount;
      });
    }

    if (permRes.success && permRes.data != null) {
      setState(() {
        _activePermissions = permRes.data!
            .where((p) => p.status.toLowerCase() == 'aktif' && p.berlakuSampai.isAfter(DateTime.now()))
            .toList();
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _pilihDanUnggah(String jenis) async {
    try {
      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (pickedFiles.isNotEmpty) {
        final picked = pickedFiles.first;
        final path = picked.path;
        final bytes = await picked.readAsBytes();

        if (path == null && bytes.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('File tidak valid atau tidak dapat dibaca.')),
            );
          }
          return;
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mengunggah dokumen $jenis...')),
        );

        final uploadRes = await _apiService.uploadIdentity(
          jenis,
          filePath: path,
          fileBytes: bytes,
          fileName: picked.name,
        );
        if (!mounted) return;

        if (uploadRes.success) {
          setState(() {
            if (jenis.toUpperCase() == 'KTP') _ktpUploaded = true;
            if (jenis.toUpperCase() == 'KK') _kkUploaded = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Dokumen $jenis berhasil diunggah!'),
              backgroundColor: WarnaAplikasi.primary,
            ),
          );
          _loadData();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(uploadRes.message.isNotEmpty ? uploadRes.message : 'Gagal mengunggah dokumen.'),
              backgroundColor: WarnaAplikasi.errorRed,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e'), backgroundColor: WarnaAplikasi.errorRed),
        );
      }
    }
  }

  Future<void> _lihatDokumen(String jenis, String title) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: WarnaAplikasi.primary),
      ),
    );

    final bytesList = await _apiService.downloadIdentityBytes(jenis);
    if (!mounted) return;
    Navigator.pop(context); // Tutup loading

    if (bytesList == null || bytesList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berkas dokumen $jenis belum tersimpan di server. Silakan tekan tombol "Ganti" untuk mengunggah berkas baru.'),
          backgroundColor: WarnaAplikasi.errorRed,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    final Uint8List uint8Bytes = Uint8List.fromList(bytesList);
    final isPdf = bytesList.length >= 4 &&
        bytesList[0] == 0x25 && // %
        bytesList[1] == 0x50 && // P
        bytesList[2] == 0x44 && // D
        bytesList[3] == 0x46;   // F

    showDialog(
      context: context,
      builder: (dialogCtx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final dialogBg = isDark ? const Color(0xFF1D2420) : Colors.white;
        final titleCol = isDark ? Colors.white : WarnaAplikasi.primaryDark;
        final textCol = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;

        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 16, 12),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: titleCol),
                ),
              ),
              IconButton(
                icon: Icon(Icons.close_rounded, size: 20, color: textCol),
                onPressed: () => Navigator.pop(dialogCtx),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: isPdf
                ? Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF283A2E) : const Color(0xFFF1F5F2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.picture_as_pdf_rounded, size: 48, color: Color(0xFFDC2626)),
                        const SizedBox(height: 12),
                        Text(
                          'Dokumen Berformat PDF',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: titleCol),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Berkas dokumen $jenis telah terverifikasi aman di server PawonTani.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: textCol),
                        ),
                      ],
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: InteractiveViewer(
                      child: Image.memory(
                        uint8Bytes,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          padding: const EdgeInsets.all(20),
                          child: Text('Gagal menampilkan pratinjau gambar.', style: TextStyle(color: textCol)),
                        ),
                      ),
                    ),
                  ),
          ),
          actionsPadding: const EdgeInsets.all(16),
          actions: [
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(dialogCtx);
                _pilihDanUnggah(jenis);
              },
              icon: const Icon(Icons.sync_rounded, size: 16),
              label: const Text('Ganti Dokumen'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: WarnaAplikasi.primary),
                foregroundColor: WarnaAplikasi.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogCtx),
              style: ElevatedButton.styleFrom(
                backgroundColor: WarnaAplikasi.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _tampilkanModalBagiIzin() {
    // Periksa izin mana saja yang saat ini sedang aktif
    final activeTypes = _activePermissions.map((p) => p.jenisDokumen.toUpperCase()).toSet();
    final hasIdentitas = activeTypes.contains('IDENTITAS') || (activeTypes.contains('KTP') && activeTypes.contains('KK'));
    final hasKtp = activeTypes.contains('KTP') || hasIdentitas;
    final hasKk = activeTypes.contains('KK') || hasIdentitas;
    final hasSppt = activeTypes.contains('SPPT');
    final hasAll = hasKtp && hasKk && hasSppt;

    // Susun daftar opsi yang belum aktif atau dapat diperbarui
    final availableOptions = <Map<String, String>>[];
    if (!hasAll) {
      availableOptions.add({'value': 'SEMUA', 'label': 'Semua Dokumen (KTP, KK, SPPT)'});
    }
    if (!hasKtp) {
      availableOptions.add({'value': 'KTP', 'label': 'Hanya KTP'});
    }
    if (!hasKk) {
      availableOptions.add({'value': 'KK', 'label': 'Hanya Kartu Keluarga'});
    }
    if (!hasSppt) {
      availableOptions.add({'value': 'SPPT', 'label': 'Hanya Bukti SPPT Lahan'});
    }

    if (availableOptions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua izin dokumen sudah aktif diberikan kepada Pengurus. Anda dapat mencabut izin terlebih dahulu jika ingin mengatur ulang.'),
          backgroundColor: WarnaAplikasi.primary,
        ),
      );
      return;
    }

    String selectedJenis = availableOptions.first['value']!;
    int masaBerlaku = 30;
    final tujuanController = TextEditingController(text: 'Administrasi Kelompok Tani');
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final sheetBg = isDark ? const Color(0xFF1D2420) : Colors.white;
        final titleColor = isDark ? Colors.white : WarnaAplikasi.primaryDark;
        final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;
        final fieldBorder = isDark ? const Color(0xFF28332C) : WarnaAplikasi.borderField;

        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: sheetBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Bagikan Izin Akses Dokumen',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: titleColor),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, size: 20, color: subColor),
                        onPressed: () => Navigator.pop(modalCtx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pilih dokumen yang ingin diizinkan untuk dibuka/diunduh oleh Pengurus kelompok tani Anda:',
                    style: TextStyle(fontSize: 12, color: subColor),
                  ),
                  const SizedBox(height: 14),

                  // Pilihan jenis dokumen
                  Text('Jenis Dokumen', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: titleColor)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedJenis,
                    dropdownColor: sheetBg,
                    style: TextStyle(fontSize: 13, color: titleColor),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: fieldBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: fieldBorder)),
                    ),
                    items: availableOptions.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt['value'],
                        child: Text(opt['label']!),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedJenis = val);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Masa berlaku
                  Text('Masa Berlaku Akses', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: titleColor)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    initialValue: masaBerlaku,
                    dropdownColor: sheetBg,
                    style: TextStyle(fontSize: 13, color: titleColor),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: fieldBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: fieldBorder)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 7, child: Text('7 Hari (1 Minggu)')),
                      DropdownMenuItem(value: 30, child: Text('30 Hari (1 Bulan)')),
                      DropdownMenuItem(value: 90, child: Text('90 Hari (3 Bulan)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => masaBerlaku = val);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Tujuan Akses
                  Text('Keperluan / Tujuan Akses', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: titleColor)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: tujuanController,
                    style: TextStyle(fontSize: 13, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Pembaruan administrasi kelompok',
                      hintStyle: TextStyle(fontSize: 12, color: subColor),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: fieldBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: fieldBorder)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Bagikan
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final tujuan = tujuanController.text.trim();
                              if (tujuan.isEmpty) {
                                ScaffoldMessenger.of(modalCtx).showSnackBar(
                                  const SnackBar(content: Text('Tujuan akses wajib diisi.')),
                                );
                                return;
                              }

                              setModalState(() => isSubmitting = true);
                              final grantRes = await _apiService.grantPermission(
                                jenisDokumen: selectedJenis,
                                tujuanAkses: tujuan,
                                masaBerlakuHari: masaBerlaku,
                              );

                              if (!modalCtx.mounted) return;
                              if (grantRes.success) {
                                Navigator.pop(modalCtx);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Izin akses dokumen berhasil dibagikan.'),
                                      backgroundColor: WarnaAplikasi.primary,
                                    ),
                                  );
                                  _loadData();
                                }
                              } else {
                                setModalState(() => isSubmitting = false);
                                ScaffoldMessenger.of(modalCtx).showSnackBar(
                                  SnackBar(
                                    content: Text(grantRes.message.isNotEmpty ? grantRes.message : 'Gagal membagikan izin.'),
                                    backgroundColor: WarnaAplikasi.errorRed,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: WarnaAplikasi.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isSubmitting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Bagikan Izin Sekarang', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _cabutIzin(ItemIzinDokumen perm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cabut Izin Akses?'),
        content: Text('Pengurus tidak akan dapat lagi melihat atau mengunduh dokumen ${perm.jenisDokumen} Anda.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: WarnaAplikasi.errorRed),
            child: const Text('Ya, Cabut Izin', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final res = await _apiService.revokePermission(perm.id);
      if (!mounted) return;
      if (res.success) {
        setState(() {
          _activePermissions.removeWhere((p) => p.id == perm.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Izin akses berhasil dicabut.'), backgroundColor: WarnaAplikasi.primary),
        );
        _loadData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.message.isNotEmpty ? res.message : 'Gagal mencabut izin.'), backgroundColor: WarnaAplikasi.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF141916) : WarnaAplikasi.primaryBackground;
    final appBarBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? Colors.white : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;
    final cardBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.border;
    final bannerBg = isDark ? const Color(0xFF1E2E24) : WarnaAplikasi.bgLightGreen;
    final bannerText = isDark ? const Color(0xFFD4E5D9) : WarnaAplikasi.textDark;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text('Dokumen & Privasi Saya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: titleColor)),
        centerTitle: true,
        backgroundColor: appBarBg,
        elevation: 0,
        iconTheme: IconThemeData(color: titleColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: WarnaAplikasi.primary))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Banner Privasi Dokumen
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bannerBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.shield_outlined, color: WarnaAplikasi.primary, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Privasi Anda Dilindungi',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: titleColor),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Dokumen KTP, KK, dan SPPT tersimpan aman di platform PawonTani. Pengurus kelompok tani hanya dapat membuka atau mengunduh jika Anda telah memberikan izin aktif.',
                                style: TextStyle(fontSize: 11, color: bannerText, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Seksi 1: Status Berkas Saya
                  Text('Daftar Dokumen Saya', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: titleColor)),
                  const SizedBox(height: 10),

                  _buildDocCard(
                    title: 'Kartu Tanda Penduduk (KTP)',
                    subtitle: _ktpUploaded ? '✓ Dokumen KTP Sudah Diunggah' : 'Belum diunggah (Wajib untuk administrasi)',
                    isUploaded: _ktpUploaded,
                    onUpload: () => _pilihDanUnggah('KTP'),
                    onView: _ktpUploaded ? () => _lihatDokumen('KTP', 'Dokumen KTP Saya') : null,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),

                  _buildDocCard(
                    title: 'Kartu Keluarga (KK)',
                    subtitle: _kkUploaded ? '✓ Dokumen KK Sudah Diunggah' : 'Belum diunggah (Wajib untuk administrasi)',
                    isUploaded: _kkUploaded,
                    onUpload: () => _pilihDanUnggah('KK'),
                    onView: _kkUploaded ? () => _lihatDokumen('KK', 'Dokumen KK Saya') : null,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),

                  _buildDocCard(
                    title: 'Bukti SPPT Lahan',
                    subtitle: _totalSppt > 0 ? '$_totalSppt berkas SPPT terhubung di daftar lahan' : 'Belum ada bukti SPPT di lahan',
                    isUploaded: _totalSppt > 0,
                    isLandDoc: true,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),

                  // Seksi 2: Izin Akses Aktif
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Izin Akses Pengurus', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: titleColor)),
                      TextButton.icon(
                        onPressed: _tampilkanModalBagiIzin,
                        icon: const Icon(Icons.share_outlined, size: 16, color: WarnaAplikasi.primary),
                        label: const Text('Bagi Izin', style: TextStyle(fontWeight: FontWeight.bold, color: WarnaAplikasi.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (_activePermissions.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Center(
                        child: Text(
                          'Belum ada izin akses yang dibagikan. Pengurus tidak dapat melihat atau mengunduh dokumen Anda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: subColor),
                        ),
                      ),
                    )
                  else
                    ..._activePermissions.map(
                      (perm) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF283A2E) : WarnaAplikasi.bgLightGreen,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.lock_open_rounded, color: WarnaAplikasi.primary, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dokumen: ${perm.jenisDokumen}',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: titleColor),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Keperluan: ${perm.tujuanAkses}',
                                    style: TextStyle(fontSize: 11, color: subColor),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Berlaku hingga: ${perm.berlakuSampai.day}/${perm.berlakuSampai.month}/${perm.berlakuSampai.year}',
                                    style: const TextStyle(fontSize: 10, color: WarnaAplikasi.primary, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: WarnaAplikasi.errorRed, size: 20),
                              tooltip: 'Cabut Izin',
                              onPressed: () => _cabutIzin(perm),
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

  Widget _buildDocCard({
    required String title,
    required String subtitle,
    required bool isUploaded,
    VoidCallback? onUpload,
    VoidCallback? onView,
    bool isLandDoc = false,
    bool isDark = false,
  }) {
    final cardBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final borderColor = isDark ? const Color(0xFF28332C) : WarnaAplikasi.border;
    final titleColor = isDark ? Colors.white : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isUploaded
                  ? (isDark ? const Color(0xFF22382A) : const Color(0xFFEBF6E0))
                  : (isDark ? const Color(0xFF382C1E) : const Color(0xFFFFF7ED)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isUploaded ? Icons.check_circle_outline_rounded : Icons.pending_actions_rounded,
              color: isUploaded ? (isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary) : const Color(0xFFF97316),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: titleColor)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 11, color: subColor)),
              ],
            ),
          ),
          if (!isLandDoc) ...[
            if (isUploaded && onView != null) ...[
              OutlinedButton.icon(
                onPressed: onView,
                icon: const Icon(Icons.visibility_outlined, size: 14),
                label: const Text('Lihat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary,
                  side: BorderSide(color: isDark ? const Color(0xFF3D5845) : WarnaAplikasi.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
              const SizedBox(width: 6),
            ],
            if (onUpload != null)
              ElevatedButton(
                onPressed: onUpload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isUploaded ? (isDark ? const Color(0xFF283A2E) : Colors.white) : WarnaAplikasi.primary,
                  foregroundColor: isUploaded ? (isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary) : Colors.white,
                  elevation: 0,
                  side: isUploaded ? BorderSide(color: isDark ? const Color(0xFF3D5845) : WarnaAplikasi.primary) : null,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                child: Text(
                  isUploaded ? 'Ganti' : 'Unggah',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
