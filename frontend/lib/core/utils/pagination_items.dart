/// Daftar item pager yang ringkas: nomor halaman, dengan `null` sebagai
/// penanda "..." untuk halaman yang dilewati.
///
/// Contoh (total 27): halaman 1 -> `1 2 3 4 5 … 27`; halaman 14 ->
/// `1 … 13 14 15 … 27`; halaman 27 -> `1 … 23 24 25 26 27`. Panjang daftar
/// dibatasi (maks. 7 item), jadi pager tidak melebar walau halamannya ratusan.
List<int?> paginationItems({required int current, required int total}) {
  if (total <= 0) return const [];
  final page = current.clamp(1, total);
  if (total <= 7) return [for (var i = 1; i <= total; i++) i];
  if (page <= 4) return [1, 2, 3, 4, 5, null, total];
  if (page >= total - 3) {
    return [1, null, for (var i = total - 4; i <= total; i++) i];
  }
  return [1, null, page - 1, page, page + 1, null, total];
}
