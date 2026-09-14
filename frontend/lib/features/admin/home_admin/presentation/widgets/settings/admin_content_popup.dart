import '../../../../../../imports.dart';

/// Helper untuk membuka salah satu layar CMS "Kelola Konten Aplikasi"
/// (Tentang Aplikasi/Bantuan & FAQ/Insight Pengukuran Emisi/Tips Ramah
/// Lingkungan/Kebijakan Privasi) sebagai POPUP (Dialog berukuran terbatas)
/// alih-alih halaman penuh lewat `context.push` - sebelumnya context.push
/// membuat layar-layar itu menutupi SELURUH viewport termasuk
/// bottomNavigationBar Admin Console di baliknya (terlihat aneh, ada dua
/// bottom nav sekaligus karena tiap layar itu bawaannya punya
/// bottomNavigationBar sendiri). Layar-layar itu sekarang menerima
/// parameter `embedded: true` untuk menyembunyikan bottomNavigationBar
/// bawaan mereka saat dibuka lewat sini.
class AdminContentPopup {
  static Future<T?> show<T>(BuildContext context, Widget child) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width < 760 ? size.width - 32 : 720.0;
    final height = size.height < 760 ? size.height - 96 : 720.0;

    return showDialog<T>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: width, height: height, child: child),
      ),
    );
  }
}
