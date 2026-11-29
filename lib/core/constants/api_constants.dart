import 'package:flutter/foundation.dart';

/// Konfigurasi konstanta API PawonTani.
/// Mendukung berbagai environment (Android Emulator, Device Fisik, Web/Desktop).
class ApiConstants {
  ApiConstants._();

  /// IP manual untuk pengujian menggunakan HP/perangkat fisik dalam satu jaringan Wi-Fi/LAN.
  /// Set ke IP Wi-Fi PC saat ini.
  static String? customDeviceIp = '192.168.110.52';

  /// Port development server Laravel.
  static const int port = 8000;

  /// Prefix rute API v1.
  static const String apiPrefix = '/api/v1';

  /// Mendapatkan Base URL secara dinamis tanpa menggunakan `dart:io`
  /// agar kompatibel secara multiplatform (Android, iOS, Web, Desktop).
  static String get baseUrl {
    // 1. Web — ikuti hostname browser (localhost / 127.0.0.1) agar sejalan dengan origin browser
    if (kIsWeb) {
      final host = Uri.base.host.isNotEmpty ? Uri.base.host : 'localhost';
      return 'http://$host:$port$apiPrefix';
    }

    // 2. Desktop OS (Windows, macOS, Linux)
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return 'http://127.0.0.1:$port$apiPrefix';
    }

    // 2. Android perangkat fisik — pakai IP custom jika diset atau lewat parameter --dart-define
    if (defaultTargetPlatform == TargetPlatform.android) {
      const envIp = String.fromEnvironment('API_IP');
      if (envIp.isNotEmpty) {
        return 'http://$envIp:$port$apiPrefix';
      }
      if (customDeviceIp != null && customDeviceIp!.isNotEmpty) {
        return 'http://$customDeviceIp:$port$apiPrefix';
      }
      // Android Emulator: host PC dipetakan ke 10.0.2.2
      return 'http://10.0.2.2:$port$apiPrefix';
    }

    // 3. Default fallback untuk iOS Simulator / platform lainnya
    return 'http://127.0.0.1:$port$apiPrefix';
  }

  // --- Timeout Jaringan ---
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // --- Endpoint Rute Autentikasi ---
  static const String loginEndpoint = '/auth/login';
  static const String meEndpoint = '/auth/me';
  static const String profileUpdateEndpoint = '/auth/profile';
  static const String logoutEndpoint = '/auth/logout';
  static const String accountEndpoint = '/auth/account';

  // --- Endpoint Rute Lahan ---
  static const String lahanEndpoint = '/lahan';

  // --- Endpoint Rute Siklus Tanam ---
  static const String siklusTanamEndpoint = '/siklus-tanam';

  // --- Endpoint Rute Beranda ---
  static const String berandaRingkasanEndpoint = '/beranda/ringkasan';

  // --- Endpoint Rute Aktivitas ---
  static const String aktivitasEndpoint = '/aktivitas';

  // --- Endpoint Rute Panen ---
  static const String panenEndpoint = '/panen';

  // --- Endpoint Rute Komoditas ---
  static const String komoditasEndpoint = '/komoditas';
  static const String hargaPasarEndpoint = '/komoditas/harga-pasar';

  // --- Endpoint Rute Marketplace & Penjualan ---
  static const String marketplaceProdukEndpoint = '/marketplace/produk';
  static const String penjualanEndpoint = '/penjualan';

  // --- Endpoint Rute Saprotan & Rekap Keuangan ---
  static const String saprotanEndpoint = '/saprotan';
  static const String saprotanPembelianEndpoint = '/saprotan/pembelian';
  static const String keuanganRekapEndpoint = '/keuangan/rekap';

  // --- Endpoint Rute Notifikasi ---
  static const String notifikasiEndpoint = '/notifikasi';
  static const String notifikasiUnreadCountEndpoint = '/notifikasi/unread-count';
  static const String notifikasiBacaSemuaEndpoint = '/notifikasi/baca-semua';
  static String notifikasiBacaEndpoint(String id) => '/notifikasi/$id/baca';

  /// Normalisasi URL gambar dari storage backend agar selalu dapat dimuat
  /// baik di Android Emulator, HP fisik, maupun Web/Desktop.
  static String? resolveImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final clean = path.trim();

    // Biarkan URL CDN pihak ketiga (Cloudinary / Unsplash) apa adanya
    if (clean.contains('res.cloudinary.com') || clean.contains('unsplash.com')) {
      return clean;
    }

    final host = baseUrl.replaceAll(apiPrefix, '');

    // Ekstrak path media internal
    final match = RegExp(r'(?:storage|media)/(.*)$', caseSensitive: false).firstMatch(clean);
    String relative;
    if (match != null && match.groupCount >= 1) {
      relative = match.group(1)!;
    } else if (clean.startsWith('http://') || clean.startsWith('https://')) {
      final uri = Uri.tryParse(clean);
      final p = uri?.path ?? '';
      relative = p.replaceFirst(RegExp(r'^/(?:api/v1/)?(?:storage|media)/'), '');
    } else {
      relative = clean.startsWith('/') ? clean.substring(1) : clean;
      relative = relative.replaceFirst(RegExp(r'^(?:api/v1/)?(?:storage|media)/'), '');
    }

    return '$host/api/v1/media/$relative';
  }
}