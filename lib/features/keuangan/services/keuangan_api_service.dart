import 'package:pawon_mobile/core/constants/api_constants.dart';
import 'package:pawon_mobile/core/network/api_response.dart';
import 'package:pawon_mobile/core/network/dio_client.dart';
import 'package:pawon_mobile/features/keuangan/models/rekap_keuangan_model.dart';
import 'package:pawon_mobile/features/keuangan/models/saprotan_model.dart';

class KeuanganApiService {
  final DioClient _client;

  KeuanganApiService({DioClient? client}) : _client = client ?? DioClient();

  Future<ApiResponse<SaprotanOverview>> getSaprotanOverview({String? kategori}) async {
    return await _client.get<SaprotanOverview>(
      ApiConstants.saprotanEndpoint,
      queryParameters: kategori != null && kategori.isNotEmpty ? {'kategori': kategori} : null,
      fromJson: (data) => SaprotanOverview.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> catatPembelianSaprotan(Map<String, dynamic> payload) async {
    return await _client.post<Map<String, dynamic>>(
      ApiConstants.saprotanPembelianEndpoint,
      data: payload,
      fromJson: (data) => Map<String, dynamic>.from(data as Map),
    );
  }

  Future<ApiResponse<RekapKeuanganModel>> getRekapKeuangan({
    String? idLahan,
    String? idSiklus,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final params = <String, dynamic>{};
    if (idLahan != null && idLahan.isNotEmpty) params['id_lahan'] = idLahan;
    if (idSiklus != null && idSiklus.isNotEmpty) params['id_siklus'] = idSiklus;
    if (tanggalMulai != null && tanggalMulai.isNotEmpty) params['tanggal_mulai'] = tanggalMulai;
    if (tanggalSelesai != null && tanggalSelesai.isNotEmpty) params['tanggal_selesai'] = tanggalSelesai;

    return await _client.get<RekapKeuanganModel>(
      ApiConstants.keuanganRekapEndpoint,
      queryParameters: params.isNotEmpty ? params : null,
      fromJson: (data) => RekapKeuanganModel.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }
}
