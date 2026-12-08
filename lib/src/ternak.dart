import 'nisab.dart';
import 'result.dart';

/// Jenis hewan ternak yang punya nisab ekor.
enum JenisTernak {
  /// Kambing / domba. Nisab 40 ekor.
  kambing,

  /// Sapi / kerbau. Nisab 30 ekor.
  sapi,

  /// Unta. Nisab 5 ekor.
  unta,
}

/// Zakat peternakan untuk kambing/domba, sapi/kerbau, dan unta.
///
/// Syarat umum: hewan digembalakan (bukan dikandangkan untuk diperdagangkan)
/// dan sudah haul 1 tahun. Hewan yang dikandangkan untuk usaha dagang
/// dihitung sebagai zakat perdagangan, bukan zakat ternak.
ZakatResult hitungTernak({
  required JenisTernak jenis,
  required int jumlah,
  required bool sudahHaul,
  bool digembalakan = true,
}) {
  if (jumlah < 0) {
    throw ArgumentError.value(jumlah, 'jumlah', 'tidak boleh negatif');
  }
  final nama = switch (jenis) {
    JenisTernak.kambing => 'kambing/domba',
    JenisTernak.sapi => 'sapi/kerbau',
    JenisTernak.unta => 'unta',
  };
  final nisab = switch (jenis) {
    JenisTernak.kambing => nisabKambing,
    JenisTernak.sapi => nisabSapi,
    JenisTernak.unta => nisabUnta,
  };
  if (jumlah < nisab) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Ternak $jumlah ekor $nama belum mencapai nisab ($nisab ekor), '
          'jadi belum wajib zakat peternakan.',
      rincian: {'jenis': nama, 'jumlah': jumlah, 'nisab': nisab},
    );
  }
  if (!digembalakan) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Ternak $jumlah ekor $nama dikandangkan untuk diperdagangkan, '
          'jadi tidak kena zakat ternak — hitung sebagai zakat '
          'perdagangan (nisab 85 gram emas, 2,5% dari nilai usaha).',
      rincian: {'jenis': nama, 'jumlah': jumlah, 'nisab': nisab},
    );
  }
  if (!sudahHaul) {
    return ZakatResult.tidakWajib(
      penjelasan:
          'Ternak $jumlah ekor $nama sudah mencapai nisab, tetapi belum '
          'genap 1 tahun (haul), jadi belum wajib zakat peternakan.',
      rincian: {'jenis': nama, 'jumlah': jumlah, 'nisab': nisab},
    );
  }
  final hewan = switch (jenis) {
    JenisTernak.kambing => _zakatKambing(jumlah),
    JenisTernak.sapi => _zakatSapi(jumlah),
    JenisTernak.unta => _zakatUnta(jumlah),
  };
  final total = hewan.fold<int>(0, (sum, h) => sum + h.jumlah);
  final daftar = hewan.map((h) => h.toString()).join(' + ');
  return ZakatResult(
    wajib: true,
    jumlahRupiah: 0,
    jumlahBarang: total.toDouble(),
    satuanBarang: 'ekor',
    hewan: hewan,
    penjelasan:
        '$jumlah ekor $nama sudah mencapai nisab dan sudah haul. '
        'Zakat yang dikeluarkan: $daftar.',
    rincian: {'jenis': nama, 'jumlah': jumlah, 'nisab': nisab},
  );
}

/// Kambing/domba: 40–120 → 1; 121–200 → 2; 201–300 → 3;
/// di atas 300 tambah 1 ekor per kelipatan 100.
List<HewanZakat> _zakatKambing(int n) {
  final ekor = n <= 120
      ? 1
      : n <= 200
          ? 2
          : n <= 300
              ? 3
              : 3 + ((n - 301) ~/ 100) + 1;
  return [
    HewanZakat(
      jenis: 'kambing',
      jumlah: ekor,
      deskripsi: 'kambing/domba umur 1 tahun (domba) atau 2 tahun (kambing)',
    ),
  ];
}

/// Sapi/kerbau: dekomposisi 30 (tabi') dan 40 (musinnah).
///
/// Algoritma ini mereproduksi persis tabel klasik 30–129 ekor:
/// 30–39 → 1 tabi'; 40–59 → 1 musinnah; 60–69 → 2 tabi';
/// 70–79 → 1 musinnah + 1 tabi'; 80–89 → 2 musinnah; 90–99 → 3 tabi';
/// 100–109 → 2 tabi' + 1 musinnah; 110–119 → 2 musinnah + 1 tabi';
/// 120–129 → 3 musinnah (alternatif 4 tabi' juga sah).
/// Di atas itu berlaku aturan yang sama: setiap 30 ekor → 1 tabi',
/// setiap 40 ekor → 1 musinnah.
List<HewanZakat> _zakatSapi(int n) {
  final (tabi, musinnah) = _dekomposisi(n, 30, 40);
  final hasil = <HewanZakat>[];
  if (tabi > 0) {
    hasil.add(
      HewanZakat(
        jenis: "tabi'",
        jumlah: tabi,
        deskripsi: 'sapi umur 1 tahun (masuk tahun ke-2)',
      ),
    );
  }
  if (musinnah > 0) {
    hasil.add(
      HewanZakat(
        jenis: 'musinnah',
        jumlah: musinnah,
        deskripsi: 'sapi umur 2 tahun (masuk tahun ke-3)',
      ),
    );
  }
  return hasil;
}

/// Unta: tabel kitab Abu Bakar (HR Bukhari 1454) untuk 5–120 ekor,
/// lalu dekomposisi 40 (bintu labun) dan 50 (hiqqah) di atas 120.
///
/// CATATAN KOREKSI: artikel Wikipedia "Zakat hewan ternak" menulis
/// 130–139 ekor → "1 hiqqah + 1 bintu labun" (hanya menutup 90 ekor).
/// Itu salah salin. Tiga sumber independen (ilmiyyah.com, Ruangguru,
/// Aswaja NU Center Jatim) dan dekomposisi hadis ("setiap 40 → bintu
/// labun, setiap 50 → hiqqah") sepakat: 130 → 1 hiqqah + 2 bintu labun.
/// Package ini memakai yang benar.
List<HewanZakat> _zakatUnta(int n) {
  if (n <= 24) {
    final ekor = (n - 5) ~/ 5 + 1; // 5–9 → 1, 10–14 → 2, dst.
    return [
      HewanZakat(
        jenis: 'kambing',
        jumlah: ekor,
        deskripsi: 'domba umur 1 tahun atau kambing umur 2 tahun',
      ),
    ];
  }
  if (n <= 35) {
    return [
      const HewanZakat(
        jenis: 'bintu makhad',
        jumlah: 1,
        deskripsi: 'unta betina genap 1 tahun (masuk tahun ke-2)',
      ),
    ];
  }
  if (n <= 45) {
    return [
      const HewanZakat(
        jenis: 'bintu labun',
        jumlah: 1,
        deskripsi: 'unta betina genap 2 tahun (masuk tahun ke-3)',
      ),
    ];
  }
  if (n <= 60) {
    return [
      const HewanZakat(
        jenis: 'hiqqah',
        jumlah: 1,
        deskripsi: 'unta betina genap 3 tahun (masuk tahun ke-4)',
      ),
    ];
  }
  if (n <= 75) {
    return [
      const HewanZakat(
        jenis: "jadza'ah",
        jumlah: 1,
        deskripsi: 'unta betina genap 4 tahun (masuk tahun ke-5)',
      ),
    ];
  }
  if (n <= 90) {
    return [
      const HewanZakat(
        jenis: 'bintu labun',
        jumlah: 2,
        deskripsi: 'unta betina genap 2 tahun (masuk tahun ke-3)',
      ),
    ];
  }
  if (n <= 120) {
    return [
      const HewanZakat(
        jenis: 'hiqqah',
        jumlah: 2,
        deskripsi: 'unta betina genap 3 tahun (masuk tahun ke-4)',
      ),
    ];
  }
  final (labun, hiqqah) = _dekomposisi(n, 40, 50);
  final hasil = <HewanZakat>[];
  if (labun > 0) {
    hasil.add(
      HewanZakat(
        jenis: 'bintu labun',
        jumlah: labun,
        deskripsi: 'unta betina genap 2 tahun (masuk tahun ke-3)',
      ),
    );
  }
  if (hiqqah > 0) {
    hasil.add(
      HewanZakat(
        jenis: 'hiqqah',
        jumlah: hiqqah,
        deskripsi: 'unta betina genap 3 tahun (masuk tahun ke-4)',
      ),
    );
  }
  return hasil;
}

/// Cari (a, b) ≥ 0 yang memaksimalkan `kecil*a + besar*b ≤ n`.
/// Bila seri, utamakan b (hewan yang lebih tua) — sesuai urutan tabel
/// klasik ("3 musinnah atau 4 tabi'" untuk 120 sapi; "4 hiqqah atau
/// 5 bintu labun" untuk 200 unta).
(int, int) _dekomposisi(int n, int kecil, int besar) {
  var bestA = 0;
  var bestB = 0;
  var bestTutup = -1;
  for (var b = 0; b * besar <= n; b++) {
    final sisa = n - b * besar;
    final a = sisa ~/ kecil;
    final tutup = a * kecil + b * besar;
    if (tutup > bestTutup || (tutup == bestTutup && b > bestB)) {
      bestTutup = tutup;
      bestA = a;
      bestB = b;
    }
  }
  return (bestA, bestB);
}
