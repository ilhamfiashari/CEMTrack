/// Implementasi non-web (mobile/desktop) - tidak ada konsep riwayat
/// browser, jadi langsung pakai [fallback] yang disediakan pemanggil.
void goBackInHistory(void Function() fallback) {
  fallback();
}
