import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../../../core/constants/common_constants.dart';
import '../../../../../../core/utils/common_utils.dart';

/// Sumber kebenaran TUNGGAL untuk item "Aktivitas Terbaru" mana yang sudah
/// ditandai dibaca - didaftarkan sebagai singleton di GetIt supaya SEMUA
/// [AdminNotificationBell] di seluruh tab admin (Dashboard, Manajemen User,
/// Kendaraan, Laporan AI) berbagi status yang sama.
///
/// Sebelumnya tiap [AdminNotificationBell] menyimpan set dismissed-nya
/// sendiri-sendiri di State lokal - karena kelima tab admin semua tetap
/// hidup bersamaan di IndexedStack, menandai "Tandai semua sudah dibaca"
/// di satu tab tidak pernah terlihat oleh lonceng di tab lain sampai
/// widget itu di-mount ulang (hard refresh). Dengan satu ValueNotifier
/// bersama, menandai dibaca di mana pun langsung memperbarui semua lonceng
/// sekaligus, sama seperti pola NotificationBadgeController di sisi User.
///
/// Statusnya juga ditulis ke secure storage ([CommonConstants
/// .adminNotificationsRead]) - ValueNotifier bersama saja cukup untuk
/// sinkron ANTAR TAB tanpa hard refresh, tapi hilang lagi begitu halaman
/// benar-benar di-reload (instance GetIt dibuat ulang dari nol). Disimpan
/// di sini supaya "sudah dibaca" bertahan lintas reload juga.
class AdminNotificationDismissController extends ValueNotifier<Set<String>> {
  AdminNotificationDismissController() : super(const {}) {
    unawaited(_hydrate());
  }

  Future<void> _hydrate() async {
    try {
      final raw = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.adminNotificationsRead,
      );
      if (raw.isEmpty) return;
      final decoded = (jsonDecode(raw) as List).cast<String>();
      value = {...value, ...decoded};
    } catch (_) {
      // Data tersimpan rusak/tidak ada - mulai dari kosong seperti biasa,
      // status "sudah dibaca" bukan hal kritis untuk fungsi halaman.
    }
  }

  void markAllRead(Iterable<String> signatures) {
    value = {...value, ...signatures};
    unawaited(_persist());
  }

  Future<void> _persist() async {
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.adminNotificationsRead,
      value: jsonEncode(value.toList()),
    );
  }
}
