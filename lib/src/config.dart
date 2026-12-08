/// Harga acuan dan parameter fiqih yang bisa diubah pemakai.
///
/// Semua default mengikuti acuan resmi yang terverifikasi pada tanggal
/// build (8 Desember 2026). Harga pasar berubah setiap hari — aplikasi
/// pemakai sebaiknya mengisi harga terbaru lewat konstruktor ini.
class ZakatConfig {
  /// Harga emas murni per gram (rupiah).
  ///
  /// Default Rp2.525.000 — harga emas batangan Antam 1 gram di Butik
  /// Logam Mulia, 8 Desember 2026.
  final double hargaEmasPerGram;

  /// Harga beras per kilogram (rupiah), dipakai untuk ekuivalen uang
  /// zakat fitrah, fidyah, dan pertanian.
  ///
  /// Default Rp16.750 — beras kualitas medium I, PIHPS Bank Indonesia,
  /// 8 Desember 2026.
  final double hargaBerasPerKg;

  /// Nisab emas dalam gram. Default 85 gram (BAZNAS / jumhur ulama).
  /// Sebagian referensi NU memakai 77,5 gram — isi di sini bila mengikuti
  /// pendapat tersebut.
  final double nisabEmasGram;

  /// Nisab perak dalam gram. Default 595 gram (jumhur ulama).
  final double nisabPerakGram;

  /// Berat beras zakat fitrah per jiwa (kg). Default 2,5 kg (BAZNAS).
  final double beratFitrahKgPerJiwa;

  /// Berat beras fidyah per hari puasa yang ditinggalkan (kg).
  /// Default 0,75 kg = 1 mud.
  final double beratFidyahKgPerHari;

  const ZakatConfig({
    this.hargaEmasPerGram = 2525000,
    this.hargaBerasPerKg = 16750,
    this.nisabEmasGram = 85,
    this.nisabPerakGram = 595,
    this.beratFitrahKgPerJiwa = 2.5,
    this.beratFidyahKgPerHari = 0.75,
  });
}
