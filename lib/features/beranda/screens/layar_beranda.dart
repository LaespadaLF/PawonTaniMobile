import 'package:flutter/material.dart';
import 'package:pawon_mobile/core/constants/api_constants.dart';
import 'package:pawon_mobile/core/network/api_response.dart';
import 'package:pawon_mobile/core/storage/pawon_database_service.dart';
import 'package:pawon_mobile/core/sync/pawon_sync_service.dart';
import 'package:pawon_mobile/core/theme/warna_aplikasi.dart';
import 'package:pawon_mobile/features/aktivitas/screens/layar_catat_aktivitas.dart';
import 'package:pawon_mobile/features/artikel/models/item_artikel.dart';
import 'package:pawon_mobile/features/artikel/screens/layar_daftar_edukasi.dart';
import 'package:pawon_mobile/features/artikel/screens/layar_detail_artikel.dart';
import 'package:pawon_mobile/features/auth/repositories/auth_repository.dart';
import 'package:pawon_mobile/features/beranda/models/beranda_ringkasan_model.dart';
import 'package:pawon_mobile/features/beranda/services/beranda_api_service.dart';
import 'package:pawon_mobile/features/beranda/widgets/aksi_cepat_beranda.dart';
import 'package:pawon_mobile/features/beranda/widgets/bagian_artikel_beranda.dart';
import 'package:pawon_mobile/features/beranda/widgets/bagian_panen_terbaru_beranda.dart';
import 'package:pawon_mobile/features/beranda/widgets/kartu_banner_petani.dart';
import 'package:pawon_mobile/features/beranda/widgets/kartu_statistik_beranda.dart';
import 'package:pawon_mobile/features/lahan/screens/layar_tambah_lahan.dart';
import 'package:pawon_mobile/features/panen/models/item_panen.dart';
import 'package:pawon_mobile/features/panen/screens/layar_catat_panen.dart';
import 'package:pawon_mobile/features/notifikasi/repositories/notifikasi_repository.dart';
import 'package:pawon_mobile/features/notifikasi/screens/layar_daftar_notifikasi.dart';
import 'package:pawon_mobile/features/panen/screens/layar_detail_panen.dart';
import 'package:pawon_mobile/features/panen/services/panen_api_service.dart';
import 'package:pawon_mobile/features/beranda/screens/layar_kalender_tanam.dart';
import 'package:pawon_mobile/features/profil/screens/layar_profil.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BerandaApiService _apiService = BerandaApiService();
  final PanenApiService _panenApiService = PanenApiService();
  BerandaRingkasanModel? _data;
  HarvestItem? _latestHarvest;
  bool _isLoadingHarvest = true;
  int _pendingSyncCount = 0;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _loadBerandaData();
    NotifikasiRepository.instance.fetchUnreadCount();
  }

  Future<void> _loadBerandaData() async {
    setState(() {
      _isLoadingHarvest = true;
    });

    NotifikasiRepository.instance.fetchUnreadCount();
    final berandaFuture = _apiService.getRingkasan();
    final panenFuture = _panenApiService.getPanenList();
    final queueCountFuture = PawonDatabaseService.instance.getPendingQueueCount();

    final results = await Future.wait([berandaFuture, panenFuture, queueCountFuture]);
    final res = results[0] as ApiResponse<BerandaRingkasanModel>;
    final panenRes = results[1] as ApiResponse<List<HarvestItem>>;
    final count = results[2] as int;

    BerandaRingkasanModel? resolvedData;
    if (res.success && res.data != null) {
      resolvedData = res.data;
    } else {
      // Fallback SQLite lokal jika API ringkasan gagal / timeout / offline
      try {
        final localLahans = await PawonDatabaseService.instance.getLocalLahanList();
        final localAktivitas = await PawonDatabaseService.instance.getLocalAktivitasList();
        
        final totalLahan = localLahans.length;
        final lahanAktif = localLahans.where((l) => (l['status_operasional'] ?? '').toString().toLowerCase() == 'aktif').length;
        final lahanIstirahat = localLahans.where((l) => (l['status_operasional'] ?? '').toString().toLowerCase() == 'istirahat').length;
        final lahanPersiapan = localLahans.where((l) => (l['status_operasional'] ?? '').toString().toLowerCase() == 'persiapan').length;
        
        double totalLuas = 0.0;
        for (var l in localLahans) {
          totalLuas += (l['luas'] as num?)?.toDouble() ?? 0.0;
        }

        final userAuth = AuthRepository.instance.currentUser;
        resolvedData = BerandaRingkasanModel(
          user: BerandaUserModel(
            nama: userAuth?.nama ?? 'Petani PawonTani',
            role: userAuth?.role ?? 'Anggota',
            kelompok: 'Kelompok Tani',
            fotoProfil: userAuth?.fotoProfil,
          ),
          statistik: BerandaStatistikModel(
            totalLahan: totalLahan,
            lahanAktif: lahanAktif,
            lahanIstirahat: lahanIstirahat,
            lahanPersiapan: lahanPersiapan,
            totalLuasHa: totalLuas,
            totalKomoditas: localLahans.map((l) => l['id_komoditas']).where((e) => e != null).toSet().length,
            komoditasList: [],
            totalAktivitas: localAktivitas.length,
          ),
          cuaca: BerandaCuacaModel(
            suhu: 28,
            kelembapan: 78,
            kecepatanAngin: 4.2,
            kodeCuaca: 2,
            kondisi: 'Cerah Berawan',
            lokasi: 'Jawa Timur',
            suhuMaks: 31,
            suhuMin: 24,
            peluangHujan: 20,
            forecastDaily: [],
          ),
          artikels: [],
        );
      } catch (_) {}
    }

    if (!mounted) return;

    setState(() {
      _pendingSyncCount = count;
      if (resolvedData != null) {
        _data = resolvedData;
      }

      if (panenRes.success && panenRes.data != null && panenRes.data!.isNotEmpty) {
        _latestHarvest = panenRes.data!.first;
      } else {
        _latestHarvest = null;
      }
      _isLoadingHarvest = false;
    });
  }

  Future<void> _handleSyncNow() async {
    setState(() => _isSyncing = true);
    final summary = await PawonSyncService.instance.syncAllPending();
    if (!mounted) return;
    setState(() => _isSyncing = false);

    if (summary.total == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data offline yang perlu disinkronkan.')),
      );
      return;
    }

    if (summary.hasFailures) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${summary.successCount} data tersinkron, ${summary.failedCount} gagal.'),
          backgroundColor: Colors.amber.shade800,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berhasil menyinkronkan seluruh data offline (${summary.successCount} data)!'),
          backgroundColor: WarnaAplikasi.primary,
        ),
      );
    }
    _loadBerandaData();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Selamat pagi,';
    if (hour >= 11 && hour < 15) return 'Selamat siang,';
    if (hour >= 15 && hour < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthRepository().currentUser;
    final userPhoto = _data?.user.fotoProfil ?? currentUser?.fotoProfil;
    final userName = _data?.user.nama ?? currentUser?.nama ?? 'Petani';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121A15) : WarnaAplikasi.primaryBackground;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadBerandaData,
          color: WarnaAplikasi.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Header: Greeting, Notification, Avatar
                _buildTopHeader(context, userName, userPhoto),
                const SizedBox(height: 16),

                // Banner Notifikasi Sinkronisasi Data Offline
                _buildOfflineSyncBanner(),

                // 2. Banner: Semangat Bertani + Cuaca Realtime
                FarmerBannerCard(
                  cuaca: _data?.cuaca,
                  onTap: () {
                    _showWeatherDetailModal(context, _data?.cuaca);
                  },
                ),
                const SizedBox(height: 20),

                // 3. Ringkasan Pertanian (2x2 Grid Lahan, Komoditas, Aktivitas)
                HomeFarmSummarySection(
                  statistik: _data?.statistik,
                  onDetailTap: () => widget.onNavigateTab?.call(1),
                  onLahanTap: () => widget.onNavigateTab?.call(1),
                  onKomoditasTap: () => widget.onNavigateTab?.call(1),
                  onPanenTap: () => widget.onNavigateTab?.call(3),
                  onPenjualanTap: () => widget.onNavigateTab?.call(2), // Buka Aktivitas
                  onKondisiTap: () => _showConditionDetailModal(context),
                ),
                const SizedBox(height: 20),

                // 4. Aksi Cepat
                HomeQuickActionsSection(
                  onAllTap: () => _showQuickActionsModal(context),
                  onTambahLahan: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddLandScreen(),
                      ),
                    ).then((value) {
                      if (value != null) _loadBerandaData();
                    });
                  },
                  onCatatAktivitas: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => RecordActivityScreen(
                          onSave: (newItem) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Aktivitas ${newItem.title} berhasil dicatat!'),
                                backgroundColor: WarnaAplikasi.primary,
                              ),
                            );
                            _loadBerandaData();
                          },
                        ),
                      ),
                    );
                  },
                  onCatatPanen: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => RecordHarvestScreen(
                          onSave: (newItem) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Hasil panen ${newItem.title} berhasil dicatat!'),
                                backgroundColor: WarnaAplikasi.primary,
                              ),
                            );
                            _loadBerandaData();
                          },
                        ),
                      ),
                    );
                  },
                  onPenjualan: () => widget.onNavigateTab?.call(4),
                ),
                const SizedBox(height: 20),

                // 5. Informasi & Panduan Pertanian
                HomeArticlesSection(
                  onAllTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LayarDaftarEdukasi()),
                    );
                  },
                  onArticleTap: (article) => _showArticleDetail(context, article),
                ),
                const SizedBox(height: 20),

                // 6. Hasil Panen Terbaru
                HomeLatestHarvestSection(
                  item: _latestHarvest,
                  isLoading: _isLoadingHarvest,
                  onAllTap: () => widget.onNavigateTab?.call(3),
                  onItemTap: (harvest) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HarvestDetailScreen(
                          item: harvest,
                          onUpdate: (_) => _loadBerandaData(),
                          onDelete: () => _loadBerandaData(),
                        ),
                      ),
                    );
                  },
                  onAddTap: () async {
                    final newItem = await Navigator.push<HarvestItem>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RecordHarvestScreen(),
                      ),
                    );
                    if (newItem != null) {
                      _loadBerandaData();
                    }
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineSyncBanner() {
    if (_pendingSyncCount <= 0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.cloud_upload_outlined,
              color: Color(0xFFD97706),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_pendingSyncCount Data Offline Tersimpan',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Data siap disinkronkan ke server',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFB45309),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _isSyncing ? null : _handleSyncNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD97706),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: _isSyncing
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Sinkronkan',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, String name, [String? userPhoto]) {
    final firstName = name.trim().split(' ').first;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textGreeting = isDark ? Colors.grey.shade400 : WarnaAplikasi.textGray;
    final textName = isDark ? Colors.white : WarnaAplikasi.primaryDark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Greeting & Name
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: textGreeting,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Pak $firstName 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: textName,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Action Icons
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Notification Button with Dynamic Badge
            InkWell(
              onTap: () => _showNotificationsModal(context),
              customBorder: const CircleBorder(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF283A2E)
                          : WarnaAplikasi.bgPaleGreen2,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : WarnaAplikasi.primaryDark,
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: NotifikasiRepository.instance.unreadCountListenable,
                    builder: (context, unreadCount, _) {
                      if (unreadCount <= 0) return const SizedBox.shrink();

                      final badgeText = unreadCount > 99 ? '99+' : unreadCount.toString();
                      return Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          decoration: BoxDecoration(
                            color: WarnaAplikasi.errorRed,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Center(
                            child: Text(
                              badgeText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Profile Avatar Button
            InkWell(
              onTap: () => _showProfileModal(context),
              customBorder: const CircleBorder(),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: WarnaAplikasi.primary,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: (userPhoto != null && userPhoto.trim().isNotEmpty)
                      ? Image.network(
                          ApiConstants.resolveImageUrl(userPhoto) ?? userPhoto,
                          fit: BoxFit.cover,
                          width: 40,
                          height: 40,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Text(
                              firstName.isNotEmpty ? firstName[0].toUpperCase() : 'P',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            firstName.isNotEmpty ? firstName[0].toUpperCase() : 'P',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showWeatherDetailModal(BuildContext context, BerandaCuacaModel? cuaca) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;
    final boxBg = isDark ? const Color(0xFF1A2E22) : WarnaAplikasi.greenLight;
    final dragColor = isDark ? const Color(0xFF3B4A40) : WarnaAplikasi.borderPale;

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final suhu = cuaca != null ? '${cuaca.suhu}°C' : '28°C';
        final kondisi = cuaca?.kondisi ?? 'Cerah Berawan';
        final lokasi = cuaca?.lokasi ?? 'Jember, Jawa Timur';
        final kelembapan = cuaca?.kelembapan ?? 80;
        final angin = cuaca?.kecepatanAngin ?? 4.0;
        final hujan = cuaca?.peluangHujan ?? 20;

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dragColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cuaca di $lokasi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    suhu,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$kondisi · Sangat baik untuk monitoring lahan dan pemupukan.',
                style: TextStyle(
                  fontSize: 13,
                  color: subColor,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: boxBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildWeatherMiniParam(context, '💧 Lembap', '$kelembapan%'),
                    _buildWeatherMiniParam(context, '💨 Angin', '$angin km/h'),
                    _buildWeatherMiniParam(context, '🌧 Hujan', '$hujan%'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WarnaAplikasi.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeatherMiniParam(BuildContext context, String label, String val) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark)),
      ],
    );
  }

  void _showConditionDetailModal(BuildContext context) {
    final stat = _data?.statistik;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;
    final dragColor = isDark ? const Color(0xFF3B4A40) : WarnaAplikasi.borderPale;

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dragColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Status Lahan Pertanian',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Saat ini Anda memiliki ${stat?.lahanAktif ?? 0} petak lahan yang aktif ditanami dari total ${stat?.totalLahan ?? 0} lahan terdaftar.',
                style: TextStyle(fontSize: 13.5, color: subColor, height: 1.4),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WarnaAplikasi.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNotificationsModal(BuildContext context) {
    // Seketika bersihkan/tandai notifikasi telah dilihat saat tombol lonceng dipencet
    NotifikasiRepository.instance.markAllAsRead();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const NotificationScreen(),
      ),
    ).then((_) {
      NotifikasiRepository.instance.fetchUnreadCount();
    });
  }

  void _showProfileModal(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const LayarProfil(),
      ),
    ).then((_) => _loadBerandaData());
  }

  void _showQuickActionsModal(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1D2420) : Colors.white;
    final titleColor = isDark ? const Color(0xFFF1F5F2) : WarnaAplikasi.primaryDark;
    final subColor = isDark ? const Color(0xFFA0B3A6) : WarnaAplikasi.textGray;
    final iconColor = isDark ? const Color(0xFF81C784) : WarnaAplikasi.primary;

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Menu Aksi Cepat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: titleColor)),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.add_location_alt_outlined, color: iconColor),
              title: Text('Tambah Lahan Baru', style: TextStyle(color: titleColor)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLandScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_calendar_outlined, color: iconColor),
              title: Text('Catat Aktivitas Tanam', style: TextStyle(color: titleColor)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => RecordActivityScreen(onSave: (_) {})));
              },
            ),
            ListTile(
              leading: Icon(Icons.calendar_month_rounded, color: iconColor),
              title: Text('Kalender Musim Tanam & Agronomi', style: TextStyle(color: titleColor)),
              subtitle: Text('Panduan fase budidaya & rekomendasi pekan ini', style: TextStyle(fontSize: 11.5, color: subColor)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LayarKalenderTanam()));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showArticleDetail(BuildContext context, ArticleItem article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LayarDetailArtikel(article: article),
      ),
    );
  }
}
