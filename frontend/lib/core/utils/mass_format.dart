/// Massa emisi dalam satuan yang enak dibaca: gram, atau kilogram mulai
/// 1.000 gram.
({String value, String unit}) massParts(double grams) {
  final size = grams.abs();
  if (size >= 1000) {
    return (value: (grams / 1000).toStringAsFixed(2), unit: 'kg');
  }
  // CH₄ dan N₂O bisa di bawah 0,01 gram; jangan dibulatkan menjadi nol.
  final decimals = size > 0 && size < .01 ? 4 : 2;
  return (value: grams.toStringAsFixed(decimals), unit: 'g');
}

String formatMass(double grams) {
  final mass = massParts(grams);
  return '${mass.value} ${mass.unit}';
}
