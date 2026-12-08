import 'config.dart';

/// Kadar zakat maal, profesi, perdagangan, dan usaha: 2,5% (1/40).
const double kadarZakatMaal = 0.025;

/// Nisab zakat pertanian: 5 wasaq = 653 kg gabah kering giling.
/// PMA Nomor 52 Tahun 2014 Pasal 14 ayat (1).
const double nisabPertanianKgGabah = 653;

/// Nisab zakat pertanian bila dihitung dalam beras: ~520 kg.
/// (653 kg gabah ≈ 520–524 kg beras; BAZNAS memakai 520 kg.)
const double nisabPertanianKgBeras = 520;

/// Kadar zakat pertanian tadah hujan / sungai / mata air (tanpa biaya).
const double kadarPertanianTadahHujan = 0.10;

/// Kadar zakat pertanian irigasi berbiaya (pompa, air berbayar, dsb.).
const double kadarPertanianIrigasi = 0.05;

/// Nisab zakat kambing/domba: 40 ekor.
const int nisabKambing = 40;

/// Nisab zakat sapi/kerbau: 30 ekor.
const int nisabSapi = 30;

/// Nisab zakat unta: 5 ekor.
const int nisabUnta = 5;

/// Nilai nisab emas dalam rupiah = [ZakatConfig.nisabEmasGram] × harga emas.
///
/// Default: 85 g × Rp2.525.000 = Rp214.625.000.
double nisabEmasRupiah(ZakatConfig config) =>
    config.nisabEmasGram * config.hargaEmasPerGram;

/// Nilai nisab perak dalam rupiah = [ZakatConfig.nisabPerakGram] × harga perak.
///
/// Harga perak wajib diisi eksplisit — package ini tidak menyediakan
/// harga perak default karena tidak ada harga acuan terverifikasi saat build.
double nisabPerakRupiah(ZakatConfig config, double hargaPerakPerGram) {
  if (hargaPerakPerGram <= 0) {
    throw ArgumentError.value(
      hargaPerakPerGram,
      'hargaPerakPerGram',
      'harus lebih dari 0',
    );
  }
  return config.nisabPerakGram * hargaPerakPerGram;
}

/// Nisab zakat profesi bulanan (metode BAZNAS): nisab tahunan 85 g emas
/// dibagi 12.
///
/// Default: 85 / 12 × Rp2.525.000 ≈ Rp17.885.417.
double nisabProfesiBulananRupiah(ZakatConfig config) =>
    nisabEmasRupiah(config) / 12;
