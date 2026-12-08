import 'config.dart';
import 'format.dart';
import 'result.dart';

/// Zakat fitrah: [ZakatConfig.beratFitrahKgPerJiwa] kg beras per jiwa
/// (default 2,5 kg), dibayar sebelum salat Idulfitri.
///
/// Hasil membawa jumlah beras (kg) dan ekuivalen rupiahnya dari harga
/// beras di config.
ZakatResult hitungFitrah({
  required int jumlahJiwa,
  ZakatConfig config = const ZakatConfig(),
}) {
  if (jumlahJiwa <= 0) {
    throw ArgumentError.value(jumlahJiwa, 'jumlahJiwa', 'harus lebih dari 0');
  }
  final kg = jumlahJiwa * config.beratFitrahKgPerJiwa;
  final rupiah = (kg * config.hargaBerasPerKg).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: rupiah,
    jumlahBarang: kg,
    satuanBarang: 'kg beras',
    penjelasan:
        'Zakat fitrah $jumlahJiwa jiwa × '
        '${formatKg(config.beratFitrahKgPerJiwa)} beras = ${formatKg(kg)} '
        'beras (≈ ${formatRupiah(rupiah)}).',
    rincian: {
      'jumlahJiwa': jumlahJiwa,
      'beratPerJiwaKg': config.beratFitrahKgPerJiwa,
      'totalKg': kg,
      'hargaBerasPerKg': config.hargaBerasPerKg,
    },
  );
}

/// Fidyah: pengganti puasa yang ditinggalkan (tidak mampu berpuasa dan
/// tidak ada harapan sembuh, atau utang puasa yang tidak sempat diqadha).
///
/// 1 mud = [ZakatConfig.beratFidyahKgPerHari] kg beras (default 0,75 kg)
/// per hari, diberikan kepada fakir miskin.
ZakatResult hitungFidyah({
  required int jumlahHari,
  ZakatConfig config = const ZakatConfig(),
}) {
  if (jumlahHari <= 0) {
    throw ArgumentError.value(jumlahHari, 'jumlahHari', 'harus lebih dari 0');
  }
  final kg = jumlahHari * config.beratFidyahKgPerHari;
  final rupiah = (kg * config.hargaBerasPerKg).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: rupiah,
    jumlahBarang: kg,
    satuanBarang: 'kg beras',
    penjelasan:
        'Fidyah $jumlahHari hari × '
        '${formatKg(config.beratFidyahKgPerHari)} beras (1 mud) = '
        '${formatKg(kg)} beras (≈ ${formatRupiah(rupiah)}), diberikan '
        'kepada fakir miskin.',
    rincian: {
      'jumlahHari': jumlahHari,
      'beratPerHariKg': config.beratFidyahKgPerHari,
      'totalKg': kg,
      'hargaBerasPerKg': config.hargaBerasPerKg,
    },
  );
}
