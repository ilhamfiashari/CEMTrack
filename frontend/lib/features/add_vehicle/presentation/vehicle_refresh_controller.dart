import 'package:flutter/foundation.dart';

/// Memberi tahu ringkasan kendaraan yang masih terbuka setelah form lain
/// menyimpan kendaraan, tanpa menunggu perpindahan tab atau reload browser.
class VehicleRefreshController extends ValueNotifier<int> {
  VehicleRefreshController() : super(0);

  void bump() => value++;
}
