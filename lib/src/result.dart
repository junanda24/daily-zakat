/// Satu jenis hewan yang wajib dikeluarkan sebagai zakat ternak.
class HewanZakat {
  /// Nama hewan zakat, mis. 'kambing', "tabi'", 'musinnah',
  /// 'bintu labun', 'hiqqah'.
  final String jenis;

  /// Jumlah ekor yang wajib dikeluarkan.
  final int jumlah;

  /// Penjelasan singkat, mis. 'sapi umur 1 tahun (masuk tahun ke-2)'.
  final String deskripsi;

  const HewanZakat({
    required this.jenis,
    required this.jumlah,
    required this.deskripsi,
  });

  @override
  String toString() => '$jumlah $jenis';
}

/// Hasil satu perhitungan zakat.
///
/// Selalu membawa [penjelasan] berbahasa Indonesia yang menyebut angka
/// nisab dan tarif yang dipakai, supaya bisa langsung ditampilkan ke
/// pengguna tanpa perlu dirangkai lagi.
class ZakatResult {
  /// Apakah zakat wajib dikeluarkan.
  final bool wajib;

  /// Jumlah zakat dalam rupiah (0 bila tidak wajib, atau bila zakatnya
  /// berupa barang/ternak tanpa ekuivalen rupiah).
  final int jumlahRupiah;

  /// Jumlah zakat dalam satuan barang, bila relevan
  /// (mis. kg beras untuk fitrah/pertanian, atau total ekor ternak).
  final double? jumlahBarang;

  /// Satuan dari [jumlahBarang], mis. 'kg beras' atau 'ekor'.
  final String? satuanBarang;

  /// Daftar hewan yang wajib dikeluarkan (hanya untuk zakat ternak).
  final List<HewanZakat> hewan;

  /// Penjelasan hasil dalam Bahasa Indonesia.
  final String penjelasan;

  /// Angka-angka mentah untuk pemakai yang mau menampilkan breakdown
  /// sendiri (nisab, tarif, dasar perhitungan, dsb.).
  final Map<String, Object?> rincian;

  const ZakatResult({
    required this.wajib,
    required this.jumlahRupiah,
    this.jumlahBarang,
    this.satuanBarang,
    this.hewan = const [],
    required this.penjelasan,
    this.rincian = const {},
  });

  /// Hasil "tidak wajib zakat" dengan penjelasan alasannya.
  factory ZakatResult.tidakWajib({
    required String penjelasan,
    Map<String, Object?> rincian = const {},
  }) {
    return ZakatResult(
      wajib: false,
      jumlahRupiah: 0,
      penjelasan: penjelasan,
      rincian: rincian,
    );
  }
}
