import 'package:geolocator/geolocator.dart';
import 'package:pawon_mobile/core/constants/api_constants.dart';
import 'package:pawon_mobile/core/network/api_response.dart';
import 'package:pawon_mobile/core/network/dio_client.dart';
import 'package:pawon_mobile/features/beranda/models/beranda_ringkasan_model.dart';

/// Service networking untuk mengambil data agregat Beranda dari backend Laravel
class BerandaApiService {
  final DioClient _client;

  BerandaApiService({DioClient? client}) : _client = client ?? DioClient();

  /// Mengambil data ringkasan beranda lengkap (Statistik, Cuaca GPS, Artikel)
  Future<ApiResponse<BerandaRingkasanModel>> getRingkasan({
    double? lat,
    double? lon,
  }) async {
    final queryParams = <String, dynamic>{};

    // Jika lat & lon tidak diberikan, ambil posisi terakhir secara instan tanpa blocking,
    // biarkan GPS berjalan di background atau gunakan default jika belum ada.
    double? targetLat = lat;
    double? targetLon = lon;

    if (targetLat == null || targetLon == null) {
      try {
        // Gunakan getLastKnownPosition agar instan tanpa menunggu lock satelit GPS (1-5 detik)
        Position? pos = await Geolocator.getLastKnownPosition();
        if (pos != null) {
          targetLat = pos.latitude;
          targetLon = pos.longitude;
        }
      } catch (_) {
        // Fallback hening
      }
    }

    if (targetLat != null && targetLon != null) {
      queryParams['lat'] = targetLat;
      queryParams['lon'] = targetLon;
    }

    return await _client.get<BerandaRingkasanModel>(
      ApiConstants.berandaRingkasanEndpoint,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
      fromJson: (data) => BerandaRingkasanModel.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }
}
