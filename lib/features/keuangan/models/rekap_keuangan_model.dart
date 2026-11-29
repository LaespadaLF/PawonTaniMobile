class RekapKeuanganModel {
  final double totalPemasukan;
  final double totalKasMasuk;
  final int jumlahTransaksiPenjualan;
  final double totalPengeluaran;
  final double labaRugiBersih;
  final Map<String, double> rincianPengeluaran;
  final double totalBelanjaSaprotan;
  final double nilaiStokTersisa;

  const RekapKeuanganModel({
    required this.totalPemasukan,
    required this.totalKasMasuk,
    required this.jumlahTransaksiPenjualan,
    required this.totalPengeluaran,
    required this.labaRugiBersih,
    required this.rincianPengeluaran,
    required this.totalBelanjaSaprotan,
    required this.nilaiStokTersisa,
  });

  factory RekapKeuanganModel.fromJson(Map<String, dynamic> json) {
    final rawRincian = json['rincian_pengeluaran'] is Map
        ? Map<String, dynamic>.from(json['rincian_pengeluaran'] as Map)
        : <String, dynamic>{};

    final rincian = <String, double>{};
    rawRincian.forEach((k, v) {
      rincian[k] = double.tryParse(v.toString()) ?? 0.0;
    });

    return RekapKeuanganModel(
      totalPemasukan: double.tryParse((json['total_pemasukan'] ?? '0').toString()) ?? 0.0,
      totalKasMasuk: double.tryParse((json['total_kas_masuk'] ?? '0').toString()) ?? 0.0,
      jumlahTransaksiPenjualan: int.tryParse((json['jumlah_transaksi_penjualan'] ?? '0').toString()) ?? 0,
      totalPengeluaran: double.tryParse((json['total_pengeluaran'] ?? '0').toString()) ?? 0.0,
      labaRugiBersih: double.tryParse((json['laba_rugi_bersih'] ?? '0').toString()) ?? 0.0,
      rincianPengeluaran: rincian,
      totalBelanjaSaprotan: double.tryParse((json['total_belanja_saprotan'] ?? '0').toString()) ?? 0.0,
      nilaiStokTersisa: double.tryParse((json['nilai_stok_tersisa'] ?? '0').toString()) ?? 0.0,
    );
  }
}
