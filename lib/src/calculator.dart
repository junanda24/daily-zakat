import 'config.dart';
import 'fitrah.dart';
import 'maal.dart';
import 'pertanian.dart';
import 'result.dart';
import 'ternak.dart';

export 'ternak.dart' show JenisTernak;

/// Satu pintu masuk untuk semua perhitungan zakat.
///
/// Immutable dan aman dipakai berulang: semua metode murni
/// (input → [ZakatResult]) dan tidak menyimpan state apa pun.
///
/// ```dart
/// final zakat = ZakatCalculator();
/// final r = zakat.maal(totalHarta: 250000000, sudahHaul: true);
/// ```
class ZakatCalculator {
  /// Harga acuan dan parameter fiqih yang dipakai semua perhitungan.
  final ZakatConfig config;

  const ZakatCalculator({this.config = const ZakatConfig()});

  /// Zakat maal atas uang, tabungan, deposito, dan harta sejenis.
  ZakatResult maal({required double totalHarta, required bool sudahHaul}) =>
      hitungMaal(totalHarta: totalHarta, sudahHaul: sudahHaul, config: config);

  /// Zakat emas (simpanan / batangan). Nisab 85 gram.
  ZakatResult emas({required double gram, required bool sudahHaul}) =>
      hitungEmas(gram: gram, sudahHaul: sudahHaul, config: config);

  /// Zakat perak (simpanan / batangan). Nisab 595 gram.
  ZakatResult perak({
    required double gram,
    required double hargaPerakPerGram,
    required bool sudahHaul,
  }) => hitungPerak(
    gram: gram,
    hargaPerakPerGram: hargaPerakPerGram,
    sudahHaul: sudahHaul,
    config: config,
  );

  /// Zakat profesi bulanan — metode BAZNAS (nisab = 85 g emas / 12).
  ZakatResult profesi({required double penghasilanBulanan}) =>
      hitungProfesi(penghasilanBulanan: penghasilanBulanan, config: config);

  /// Zakat profesi tahunan (nisab 85 g emas per tahun).
  ZakatResult profesiTahunan({required double penghasilanTahunan}) =>
      hitungProfesiTahunan(
        penghasilanTahunan: penghasilanTahunan,
        config: config,
      );

  /// Zakat perdagangan (modal + laba + piutang − utang jatuh tempo).
  ZakatResult perdagangan({
    required double modal,
    required double keuntungan,
    double piutangLancar = 0,
    double utangJatuhTempo = 0,
    required bool sudahHaul,
  }) => hitungPerdagangan(
    modal: modal,
    keuntungan: keuntungan,
    piutangLancar: piutangLancar,
    utangJatuhTempo: utangJatuhTempo,
    sudahHaul: sudahHaul,
    config: config,
  );

  /// Zakat usaha unggas / perikanan (nisab 85 g emas, 2,5%).
  ZakatResult unggasIkan({required double nilaiUsaha, required bool sudahHaul}) =>
      hitungUnggasIkan(
        nilaiUsaha: nilaiUsaha,
        sudahHaul: sudahHaul,
        config: config,
      );

  /// Zakat pertanian / hasil bumi. Tanpa haul — setiap panen.
  ZakatResult pertanian({
    required double hasilKg,
    required bool irigasiBerbiaya,
    bool dalamBeras = false,
    double? hargaPerKg,
  }) => hitungPertanian(
    hasilKg: hasilKg,
    irigasiBerbiaya: irigasiBerbiaya,
    dalamBeras: dalamBeras,
    hargaPerKg: hargaPerKg,
    config: config,
  );

  /// Zakat peternakan (kambing/domba, sapi/kerbau, unta).
  ZakatResult ternak({
    required JenisTernak jenis,
    required int jumlah,
    required bool sudahHaul,
    bool digembalakan = true,
  }) => hitungTernak(
    jenis: jenis,
    jumlah: jumlah,
    sudahHaul: sudahHaul,
    digembalakan: digembalakan,
  );

  /// Zakat fitrah per jiwa (default 2,5 kg beras).
  ZakatResult fitrah({required int jumlahJiwa}) =>
      hitungFitrah(jumlahJiwa: jumlahJiwa, config: config);

  /// Fidyah per hari puasa yang ditinggalkan (default 0,75 kg beras).
  ZakatResult fidyah({required int jumlahHari}) =>
      hitungFidyah(jumlahHari: jumlahHari, config: config);
}
