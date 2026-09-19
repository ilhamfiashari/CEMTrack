import 'package:flutter/material.dart';

import '../../../../../../core/core_imports.dart';
import '../../../../../../l10n/generated/app_localizations.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../dashboard_colors.dart';

/// Satu baris "Aktivitas Terbaru" - dibangun dari tren ringkasan ASLI yang
/// sudah diambil untuk kartu Ringkasan Emisi/Dashboard (summaryCards +
/// summaryTrends), BUKAN data karangan. Dipakai bersama oleh kartu
/// "Aktivitas Terbaru" di dashboard ini dan panel lonceng notifikasi
/// ([AdminNotificationBell]) supaya isinya selalu sama & konsisten.
class AdminActivityItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  /// Tab tujuan saat ringkasan ini dipilih dari panel notifikasi admin.
  /// Indeks mengikuti urutan [HomeAdminScreen]: Dashboard, User, Kendaraan.
  final int destinationTab;

  /// Label periode ("minggu ini", dst.) - ditaruh di posisi yang sama
  /// dengan jam pada notifikasi bergaya sisi User (mis. "14:32"), meski
  /// isinya beda (di sini benar-benar label periode, bukan jam kejadian
  /// spesifik - lihat catatan di [buildAdminActivityItems]).
  final String trailing;

  /// Tanda unik metrik ini ("total_user", dst.) - dipakai
  /// [AdminNotificationBell] untuk mengingat item mana yang sudah
  /// "ditandai dibaca" dalam sesi berjalan. Digabung dengan [subtitle]
  /// supaya kalau nilainya berubah lagi (tren baru), item itu otomatis
  /// dianggap "belum dibaca" lagi walau tandanya sama.
  final String dismissKey;

  const AdminActivityItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.destinationTab,
    required this.trailing,
    required this.dismissKey,
  });

  String get dismissSignature => '$dismissKey|$subtitle';
}

/// Dibangun dari tren ringkasan ASLI (summaryCards + summaryTrends) yang
/// sudah diambil untuk dashboard - BUKAN log aktivitas per kejadian
/// (tidak ada tabel audit-log di backend). Jadi setiap "baris notifikasi"
/// di sini sebenarnya rangkuman tren periode berjalan, bukan satu kejadian
/// dengan jam spesifik seperti pada sisi User - field [AdminActivityItem.
/// trailing] sengaja diisi label periode ("minggu ini"), bukan jam,
/// supaya tidak mengarang data yang tidak benar-benar ada.
List<AdminActivityItem> buildAdminActivityItems(
    AppLocalizations l10n, AdminDashboardResponse? dashboardData) {
  if (dashboardData == null) return const [];

  final trends = dashboardData.summaryTrends;
  final cards = dashboardData.summaryCards;

  // trailing diambil dari terjemahan lokal (adminTrendThisWeek/
  // adminTrendVsLastWeek), BUKAN trend.label mentah dari API - trend.label
  // adalah teks Bahasa Indonesia tetap dari backend ("minggu ini",
  // "dibanding 7 hari lalu") yang tidak ikut berubah walau locale aplikasi
  // di-set ke Inggris. isPeriodLabel membedakan dua jenis label ("minggu
  // ini" vs "dibanding 7 hari lalu") persis seperti field mana yang
  // dipakai backend per metrik (lihat AdminController::getDashboardStats).
  AdminActivityItem? item(
    String key,
    String title,
    IconData icon,
    Color color,
    bool isPeriodLabel,
    int destinationTab,
  ) {
    final trend = trends[key];
    if (trend == null) return null;
    final change = trend.change;
    if (change == 0) return null;
    final value = cards[key];
    final sign = change > 0 ? '+' : '';
    final changeLabel = trend.isDirectDiff
        ? '$sign${change.toStringAsFixed(0)}'
        : '$sign${change.toStringAsFixed(1)}%';
    return AdminActivityItem(
      icon: icon,
      color: color,
      title: title,
      subtitle: '${value ?? '-'} · $changeLabel',
      destinationTab: destinationTab,
      trailing:
          isPeriodLabel ? l10n.adminTrendThisWeek : l10n.adminTrendVsLastWeek,
      dismissKey: key,
    );
  }

  return [
    item(
      'total_user',
      l10n.adminTotalUsers,
      Icons.person_add_alt_1_rounded,
      const Color(0xFF3B41E3),
      true,
      1,
    ),
    item(
      'total_vehicle',
      l10n.adminTotalVehicles,
      Icons.directions_car_rounded,
      const Color(0xFFFF9800),
      true,
      2,
    ),
    item('total_trips', l10n.overviewTripsLabel, Icons.alt_route_rounded,
        colorSuccess, true, 0),
    item('total_distance_km', l10n.overviewDistanceLabel, Icons.route_rounded,
        const Color(0xFF2D74FF), false, 0),
    item(
      'avg_eco_score_pct',
      l10n.adminAvgEcoScore,
      Icons.eco_rounded,
      colorSuccess,
      false,
      0,
    ),
    item(
      'avg_co2_kg',
      l10n.adminMetricCo2,
      Icons.cloud_outlined,
      const Color(0xFF6777EF),
      false,
      0,
    ),
    item(
      'avg_ch4_kg',
      l10n.adminMetricCh4,
      Icons.bubble_chart_outlined,
      const Color(0xFFF59E0B),
      false,
      0,
    ),
    item(
      'avg_n2o_kg',
      l10n.adminMetricN2o,
      Icons.science_outlined,
      const Color(0xFF8B5CF6),
      false,
      0,
    ),
    item(
      'total_co2e_kg',
      l10n.overviewEmissionLabel,
      Icons.co2_rounded,
      const Color(0xFFE45757),
      false,
      0,
    ),
  ].whereType<AdminActivityItem>().toList();
}

/// Kartu "Aktivitas Terbaru" di dashboard - posisinya sejajar dengan "Top
/// Kendaraan" dan "Top User" di baris bawah, seperti mockup.
class RecentActivityCard extends StatelessWidget {
  final AdminDashboardResponse data;

  const RecentActivityCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = buildAdminActivityItems(l10n, data);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminRecentActivityTitle,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: DashboardColors.textPrimary)),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.adminNoSignificantChanges,
                style: TextStyle(
                    fontSize: 12, color: DashboardColors.textSecondary),
              ),
            )
          else
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: item.color.withAlpha(24),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item.icon, size: 16, color: item.color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: DashboardColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text(item.subtitle,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: DashboardColors.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(item.trailing,
                          style: TextStyle(
                              fontSize: 10,
                              color: DashboardColors.textSecondary)),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
