/// Format angka menjadi string rupiah Indonesia, mis. `Rp214.625.000`.
///
/// Tidak memakai package `intl` supaya package ini tetap zero dependency.
String formatRupiah(num nilai) {
  final bulat = nilai.round();
  final negatif = bulat < 0;
  final digit = bulat.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digit.length; i++) {
    if (i > 0 && (digit.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digit[i]);
  }
  return '${negatif ? '-' : ''}Rp$buffer';
}

/// Format bilangan kg dengan pemisah desimal koma ala Indonesia,
/// mis. `2,5 kg`. Angka bulat ditampilkan tanpa desimal.
String formatKg(double kg) {
  final teks = kg % 1 == 0
      ? kg.toInt().toString()
      : kg.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll('.', ',');
  return '$teks kg';
}
