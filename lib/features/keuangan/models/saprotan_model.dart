class StokSaprotanItem {
  final String idSaprotan;
  final String namaBarang;
  final String kategori;
  final String satuan;
  final double stokTersedia;
  final double hargaRataPerUnit;
  final double nilaiStokTersisa;

  const StokSaprotanItem({
    required this.idSaprotan,
    required this.namaBarang,
    required this.kategori,
    required this.satuan,
    required this.stokTersedia,
    required this.hargaRataPerUnit,
    required this.nilaiStokTersisa,
  });

  factory StokSaprotanItem.fromJson(Map<String, dynamic> json) {
    return StokSaprotanItem(
      idSaprotan: (json['id_saprotan'] ?? '').toString(),
      namaBarang: (json['nama_barang'] ?? '').toString(),
      kategori: (json['kategori'] ?? 'pupuk').toString(),
      satuan: (json['satuan'] ?? 'kg').toString(),
      stokTersedia: double.tryParse((json['stok_tersedia'] ?? '0').toString()) ?? 0.0,
      hargaRataPerUnit: double.tryParse((json['harga_rata_per_unit'] ?? '0').toString()) ?? 0.0,
      nilaiStokTersisa: double.tryParse((json['nilai_stok_tersisa'] ?? '0').toString()) ?? 0.0,
    );
  }
}

class PembelianSaprotanItem {
  final String idPembelian;
  final String idSaprotan;
  final String namaBarang;
  final String kategori;
  final String satuan;
  final double jumlah;
  final double totalHarga;
  final double hargaPerUnit;
  final String tanggalBeli;
  final String? tokoPemasok;
  final String? catatan;

  const PembelianSaprotanItem({
    required this.idPembelian,
    required this.idSaprotan,
    required this.namaBarang,
    required this.kategori,
    required this.satuan,
    required this.jumlah,
    required this.totalHarga,
    required this.hargaPerUnit,
    required this.tanggalBeli,
    this.tokoPemasok,
    this.catatan,
  });

  factory PembelianSaprotanItem.fromJson(Map<String, dynamic> json) {
    return PembelianSaprotanItem(
      idPembelian: (json['id_pembelian'] ?? '').toString(),
      idSaprotan: (json['id_saprotan'] ?? '').toString(),
      namaBarang: (json['nama_barang'] ?? '-').toString(),
      kategori: (json['kategori'] ?? 'pupuk').toString(),
      satuan: (json['satuan'] ?? 'kg').toString(),
      jumlah: double.tryParse((json['jumlah'] ?? '0').toString()) ?? 0.0,
      totalHarga: double.tryParse((json['total_harga'] ?? '0').toString()) ?? 0.0,
      hargaPerUnit: double.tryParse((json['harga_per_unit'] ?? '0').toString()) ?? 0.0,
      tanggalBeli: (json['tanggal_beli'] ?? '').toString(),
      tokoPemasok: json['toko_pemasok']?.toString(),
      catatan: json['catatan']?.toString(),
    );
  }
}

class SaprotanOverview {
  final List<StokSaprotanItem> stok;
  final List<PembelianSaprotanItem> riwayatPembelian;
  final double totalNilaiStok;

  const SaprotanOverview({
    required this.stok,
    required this.riwayatPembelian,
    required this.totalNilaiStok,
  });

  factory SaprotanOverview.fromJson(Map<String, dynamic> json) {
    final rawStok = json['stok'] is List ? json['stok'] as List : const [];
    final rawRiwayat = json['riwayat_pembelian'] is List ? json['riwayat_pembelian'] as List : const [];
    return SaprotanOverview(
      stok: rawStok
          .map((e) => StokSaprotanItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      riwayatPembelian: rawRiwayat
          .map((e) => PembelianSaprotanItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      totalNilaiStok: double.tryParse((json['total_nilai_stok'] ?? '0').toString()) ?? 0.0,
    );
  }
}
