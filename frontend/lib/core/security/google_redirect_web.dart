import 'dart:js_interop';

@JS('cemtrackClearGoogleRedirectCode')
external void _clearFromUrl();

/// Kode sekali-pakai yang dikembalikan server setelah Google mengarahkan
/// browser ke `/login?google_redirect_code=...`, atau null bila tidak ada.
String? pendingGoogleRedirectCode() {
  final code = Uri.base.queryParameters['google_redirect_code'];
  return code == null || code.isEmpty ? null : code;
}

/// Membuang kode dari address bar dan history begitu sudah dibaca, supaya
/// tidak dipakai ulang saat refresh dan tidak tertinggal di riwayat browser.
void clearGoogleRedirectCode() {
  try {
    _clearFromUrl();
  } catch (_) {
    // index.html lama (cache service worker) belum punya fungsinya; kodenya
    // tetap kedaluwarsa sendiri dalam dua menit dan hanya berlaku sekali.
  }
}
