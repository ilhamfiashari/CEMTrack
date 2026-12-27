/// CH₄ dan N₂O jauh lebih kecil dari CO₂; dua angka di belakang koma akan
/// menampilkannya sebagai nol.
String formatKg(double value) {
  final size = value.abs();
  if (size == 0) return '0';
  if (size < .1) return value.toStringAsFixed(4);
  return value.toStringAsFixed(size < 1 ? 3 : 2);
}
