import 'config.dart';
import 'format.dart';
import 'nisab.dart';
import 'result.dart';

/// Zakat pertanian / hasil bumi (padi, jagung, kurma, dsb.).
///
/// - Nisab: 5 wasaq = 653 kg gabah, atau 520 kg bila dihitung dalam beras
///   ([dalamBeras] = true). Acuan: PMA Nomor 52 Tahun 2014 Pasal 14.
/// - Tarif: 10% bila diairi hujan/sungai/mata air tanpa biaya,
///   5% bila irigasi berbiaya (pompa, air berbayar).
/// - Tanpa haul: zakat ditunaikan setiap kali panen.
ZakatResult hitungPertanian({
  required double hasilKg,
  required bool irigasiBerbiaya,
  bool dalamBeras = false,
  double? hargaPerKg,
  ZakatConfig config = const ZakatConfig(),
}) {
  if (hasilKg < 0) {
    throw ArgumentError.value(hasilKg, 'hasilKg', 'tidak boleh negatif');
  }
  if (hargaPerKg != null && hargaPerKg <= 0) {
    throw ArgumentError.value(hargaPerKg, 'hargaPerKg', 'harus lebih dari 0');
  }
  final nisab = dalamBeras ? nisabPertanianKgBeras : nisabPertanianKgGabah;
  final satuan = dalamBeras ? 'beras' : 'gabah';
  if (hasilKg < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Hasil panen ${formatKg(hasilKg)} $satuan belum mencapai nisab '
          '5 wasaq (${formatKg(nisab)} $satuan), jadi belum wajib zakat '
          'pertanian.',
      rincian: {'hasilKg': hasilKg, 'nisabKg': nisab, 'satuan': satuan},
    );
  }
  final tarif = irigasiBerbiaya
      ? kadarPertanianIrigasi
      : kadarPertanianTadahHujan;
  final zakatKg = hasilKg * tarif;
  final harga = hargaPerKg ?? config.hargaBerasPerKg;
  final zakatRp = (zakatKg * harga).round();
  final cara = irigasiBerbiaya
      ? 'irigasi berbiaya (5%)'
      : 'tadah hujan / alami (10%)';
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakatRp,
    jumlahBarang: zakatKg,
    satuanBarang: 'kg $satuan',
    penjelasan:
        'Hasil panen ${formatKg(hasilKg)} $satuan sudah mencapai nisab '
        '(${formatKg(nisab)} $satuan). Pengairan $cara, jadi zakat '
        '${(tarif * 100).toStringAsFixed(0)}% = ${formatKg(zakatKg)} $satuan '
        '(≈ ${formatRupiah(zakatRp)}).',
    rincian: {
      'hasilKg': hasilKg,
      'nisabKg': nisab,
      'satuan': satuan,
      'tarif': tarif,
      'zakatKg': zakatKg,
      'hargaPerKg': harga,
    },
  );
}
