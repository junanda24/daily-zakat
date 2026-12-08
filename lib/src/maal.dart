import 'config.dart';
import 'format.dart';
import 'nisab.dart';
import 'result.dart';

void _cekTidakNegatif(double nilai, String nama) {
  if (nilai < 0) {
    throw ArgumentError.value(nilai, nama, 'tidak boleh negatif');
  }
}

void _cekPositif(double nilai, String nama) {
  if (nilai <= 0) {
    throw ArgumentError.value(nilai, nama, 'harus lebih dari 0');
  }
}

/// Zakat maal atas uang, tabungan, deposito, dan harta sejenis.
///
/// Wajib bila total harta mencapai nisab emas ([ZakatConfig.nisabEmasGram]
/// × harga emas, default Rp214.625.000) dan sudah haul (dimiliki 1 tahun
/// hijriah). Tarif 2,5%.
ZakatResult hitungMaal({
  required double totalHarta,
  required bool sudahHaul,
  ZakatConfig config = const ZakatConfig(),
}) {
  _cekTidakNegatif(totalHarta, 'totalHarta');
  final nisab = nisabEmasRupiah(config);
  if (totalHarta < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Harta ${formatRupiah(totalHarta)} belum mencapai nisab emas '
          '(${formatRupiah(nisab)}), jadi belum wajib zakat maal.',
      rincian: {'totalHarta': totalHarta, 'nisab': nisab},
    );
  }
  if (!sudahHaul) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Harta ${formatRupiah(totalHarta)} sudah mencapai nisab '
          '(${formatRupiah(nisab)}), tetapi belum genap 1 tahun (haul), '
          'jadi belum wajib zakat maal.',
      rincian: {'totalHarta': totalHarta, 'nisab': nisab},
    );
  }
  final zakat = (totalHarta * kadarZakatMaal).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakat,
    penjelasan:
        'Harta ${formatRupiah(totalHarta)} sudah mencapai nisab '
        '(${formatRupiah(nisab)}) dan sudah haul. Zakat maal 2,5% = '
        '${formatRupiah(zakat)}.',
    rincian: {'totalHarta': totalHarta, 'nisab': nisab, 'tarif': 0.025},
  );
}

/// Zakat emas (perhiasan simpanan / batangan).
///
/// Nisab 85 gram (bisa diubah lewat [ZakatConfig.nisabEmasGram]).
/// Zakat 2,5% — dikembalikan dalam gram dan rupiah.
ZakatResult hitungEmas({
  required double gram,
  required bool sudahHaul,
  ZakatConfig config = const ZakatConfig(),
}) {
  _cekTidakNegatif(gram, 'gram');
  final nisab = config.nisabEmasGram;
  if (gram < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Emas ${formatKg(gram)} belum mencapai nisab '
          '(${formatKg(nisab)}), jadi belum wajib zakat.',
      rincian: {'gram': gram, 'nisabGram': nisab},
    );
  }
  if (!sudahHaul) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Emas ${formatKg(gram)} sudah mencapai nisab, tetapi belum '
          'genap 1 tahun (haul), jadi belum wajib zakat.',
      rincian: {'gram': gram, 'nisabGram': nisab},
    );
  }
  final zakatGram = gram * kadarZakatMaal;
  final zakatRp = (zakatGram * config.hargaEmasPerGram).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakatRp,
    jumlahBarang: zakatGram,
    satuanBarang: 'gram emas',
    penjelasan:
        'Emas ${formatKg(gram)} sudah mencapai nisab dan sudah haul. '
        'Zakat 2,5% = ${formatKg(zakatGram)} emas '
        '(≈ ${formatRupiah(zakatRp)}).',
    rincian: {
      'gram': gram,
      'nisabGram': nisab,
      'zakatGram': zakatGram,
      'tarif': 0.025,
    },
  );
}

/// Zakat perak (simpanan / batangan).
///
/// Nisab 595 gram. Harga perak wajib diisi eksplisit — tidak ada harga
/// default karena tidak ada harga acuan terverifikasi saat package dibuat.
ZakatResult hitungPerak({
  required double gram,
  required double hargaPerakPerGram,
  required bool sudahHaul,
  ZakatConfig config = const ZakatConfig(),
}) {
  _cekTidakNegatif(gram, 'gram');
  _cekPositif(hargaPerakPerGram, 'hargaPerakPerGram');
  final nisab = config.nisabPerakGram;
  if (gram < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Perak ${formatKg(gram)} belum mencapai nisab '
          '(${formatKg(nisab)}), jadi belum wajib zakat.',
      rincian: {'gram': gram, 'nisabGram': nisab},
    );
  }
  if (!sudahHaul) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Perak ${formatKg(gram)} sudah mencapai nisab, tetapi belum '
          'genap 1 tahun (haul), jadi belum wajib zakat.',
      rincian: {'gram': gram, 'nisabGram': nisab},
    );
  }
  final zakatGram = gram * kadarZakatMaal;
  final zakatRp = (zakatGram * hargaPerakPerGram).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakatRp,
    jumlahBarang: zakatGram,
    satuanBarang: 'gram perak',
    penjelasan:
        'Perak ${formatKg(gram)} sudah mencapai nisab dan sudah haul. '
        'Zakat 2,5% = ${formatKg(zakatGram)} perak '
        '(≈ ${formatRupiah(zakatRp)}).',
    rincian: {
      'gram': gram,
      'nisabGram': nisab,
      'zakatGram': zakatGram,
      'tarif': 0.025,
    },
  );
}

/// Zakat profesi / penghasilan bulanan — metode BAZNAS.
///
/// Nisab bulanan = nisab emas setahun (85 g) dibagi 12
/// (default ≈ Rp17.885.417). Bila penghasilan sebulan mencapai nisab,
/// zakat 2,5% langsung dikeluarkan saat menerima gaji — tanpa menunggu haul.
ZakatResult hitungProfesi({
  required double penghasilanBulanan,
  ZakatConfig config = const ZakatConfig(),
}) {
  _cekTidakNegatif(penghasilanBulanan, 'penghasilanBulanan');
  final nisab = nisabProfesiBulananRupiah(config);
  if (penghasilanBulanan < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Penghasilan ${formatRupiah(penghasilanBulanan)} belum mencapai '
          'nisab bulanan (${formatRupiah(nisab)}), jadi belum wajib zakat '
          'profesi bulan ini.',
      rincian: {'penghasilanBulanan': penghasilanBulanan, 'nisab': nisab},
    );
  }
  final zakat = (penghasilanBulanan * kadarZakatMaal).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakat,
    penjelasan:
        'Penghasilan ${formatRupiah(penghasilanBulanan)} sudah mencapai '
        'nisab bulanan (${formatRupiah(nisab)}). Zakat profesi 2,5% = '
        '${formatRupiah(zakat)}.',
    rincian: {
      'penghasilanBulanan': penghasilanBulanan,
      'nisab': nisab,
      'tarif': 0.025,
    },
  );
}

/// Zakat profesi dihitung tahunan: nisab 85 g emas per tahun, tarif 2,5%
/// dari total penghasilan setahun.
ZakatResult hitungProfesiTahunan({
  required double penghasilanTahunan,
  ZakatConfig config = const ZakatConfig(),
}) {
  _cekTidakNegatif(penghasilanTahunan, 'penghasilanTahunan');
  final nisab = nisabEmasRupiah(config);
  if (penghasilanTahunan < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Penghasilan setahun ${formatRupiah(penghasilanTahunan)} belum '
          'mencapai nisab tahunan (${formatRupiah(nisab)}), jadi belum '
          'wajib zakat profesi.',
      rincian: {'penghasilanTahunan': penghasilanTahunan, 'nisab': nisab},
    );
  }
  final zakat = (penghasilanTahunan * kadarZakatMaal).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakat,
    penjelasan:
        'Penghasilan setahun ${formatRupiah(penghasilanTahunan)} sudah '
        'mencapai nisab (${formatRupiah(nisab)}). Zakat profesi 2,5% = '
        '${formatRupiah(zakat)}.',
    rincian: {
      'penghasilanTahunan': penghasilanTahunan,
      'nisab': nisab,
      'tarif': 0.025,
    },
  );
}

/// Zakat perdagangan.
///
/// Dasar = modal + keuntungan + piutang lancar − utang jatuh tempo.
/// Wajib bila dasar mencapai nisab emas dan sudah haul. Tarif 2,5%.
ZakatResult hitungPerdagangan({
  required double modal,
  required double keuntungan,
  double piutangLancar = 0,
  double utangJatuhTempo = 0,
  required bool sudahHaul,
  ZakatConfig config = const ZakatConfig(),
}) {
  _cekTidakNegatif(modal, 'modal');
  _cekTidakNegatif(keuntungan, 'keuntungan');
  _cekTidakNegatif(piutangLancar, 'piutangLancar');
  _cekTidakNegatif(utangJatuhTempo, 'utangJatuhTempo');
  final dasar = modal + keuntungan + piutangLancar - utangJatuhTempo;
  final nisab = nisabEmasRupiah(config);
  if (dasar < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Nilai dagangan ${formatRupiah(dasar)} belum mencapai nisab '
          '(${formatRupiah(nisab)}), jadi belum wajib zakat perdagangan.',
      rincian: {'dasar': dasar, 'nisab': nisab},
    );
  }
  if (!sudahHaul) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Nilai dagangan ${formatRupiah(dasar)} sudah mencapai nisab, '
          'tetapi usaha belum genap 1 tahun (haul), jadi belum wajib '
          'zakat perdagangan.',
      rincian: {'dasar': dasar, 'nisab': nisab},
    );
  }
  final zakat = (dasar * kadarZakatMaal).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakat,
    penjelasan:
        'Nilai dagangan ${formatRupiah(dasar)} (modal '
        '${formatRupiah(modal)} + laba ${formatRupiah(keuntungan)} + '
        'piutang ${formatRupiah(piutangLancar)} − utang '
        '${formatRupiah(utangJatuhTempo)}) sudah mencapai nisab dan sudah '
        'haul. Zakat perdagangan 2,5% = ${formatRupiah(zakat)}.',
    rincian: {
      'modal': modal,
      'keuntungan': keuntungan,
      'piutangLancar': piutangLancar,
      'utangJatuhTempo': utangJatuhTempo,
      'dasar': dasar,
      'nisab': nisab,
      'tarif': 0.025,
    },
  );
}

/// Zakat usaha unggas / perikanan (ayam, bebek, ikan, dsb.).
///
/// Berbeda dengan unta/sapi/kambing, ternak unggas dan ikan tidak punya
/// nisab ekor — dihitung dari nilai usaha seperti perdagangan:
/// nisab 85 g emas, tarif 2,5%, syarat haul.
ZakatResult hitungUnggasIkan({
  required double nilaiUsaha,
  required bool sudahHaul,
  ZakatConfig config = const ZakatConfig(),
}) {
  _cekTidakNegatif(nilaiUsaha, 'nilaiUsaha');
  final nisab = nisabEmasRupiah(config);
  if (nilaiUsaha < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Nilai usaha ${formatRupiah(nilaiUsaha)} belum mencapai nisab '
          '85 gram emas (${formatRupiah(nisab)}), jadi belum wajib zakat.',
      rincian: {'nilaiUsaha': nilaiUsaha, 'nisab': nisab},
    );
  }
  if (!sudahHaul) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Nilai usaha ${formatRupiah(nilaiUsaha)} sudah mencapai nisab, '
          'tetapi belum genap 1 tahun (haul), jadi belum wajib zakat.',
      rincian: {'nilaiUsaha': nilaiUsaha, 'nisab': nisab},
    );
  }
  final zakat = (nilaiUsaha * kadarZakatMaal).round();
  return ZakatResult(
    wajib: true,
    jumlahRupiah: zakat,
    penjelasan:
        'Nilai usaha ${formatRupiah(nilaiUsaha)} sudah mencapai nisab '
        '85 gram emas dan sudah haul. Zakat 2,5% = ${formatRupiah(zakat)}.',
    rincian: {'nilaiUsaha': nilaiUsaha, 'nisab': nisab, 'tarif': 0.025},
  );
}
