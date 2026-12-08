# Spec — daily_zakat

## Capability: Perhitungan zakat Indonesia (pure Dart, zero dependency)

### R-01 Zakat Maal (uang, emas, perak)

- **SHALL** `ZakatCalculator.maal(totalHarta, sudahHaul)` mengembalikan wajib
  = true dan jumlah = 2,5% dari total harta WHEN total harta ≥ nisab emas
  (85 g × harga emas) AND sudahHaul = true.
- **SHALL** mengembalikan wajib = false WHEN total harta < nisab ATAU
  sudahHaul = false, dengan penjelasan yang menyebut angka nisabnya.
- **SHALL** `emas(gram, sudahHaul)` memakai nisab 85 gram; jumlah zakat
  dikembalikan dalam gram dan rupiah.
- **SHALL** `perak(gram, hargaPerakPerGram, sudahHaul)` memakai nisab 595 gram.
- **SHALL** semua nilai uang dibulatkan ke rupiah terdekat (integer).

### R-02 Zakat Profesi

- **SHALL** `profesi(penghasilanBulanan)` memakai nisab bulanan = 85 g emas / 12
  (metode BAZNAS); wajib = true WHEN penghasilan ≥ nisab bulanan,
  jumlah = 2,5% penghasilan bulan itu.
- **SHALL** `profesiTahunan(penghasilanTahunan)` memakai nisab 85 g emas/tahun.

### R-03 Zakat Perdagangan

- **SHALL** `perdagangan(modal, keuntungan, piutang, utang, sudahHaul)`
  menghitung dasar = modal + keuntungan + piutang − utang; wajib WHEN
  dasar ≥ nisab emas AND sudahHaul; jumlah = 2,5% dasar.
- **SHALL** dasar negatif diperlakukan sebagai 0 (tidak wajib).

### R-04 Zakat Pertanian

- **SHALL** `pertanian(hasilKg, irigasiBerbiaya)` memakai nisab 653 kg gabah
  (atau 520 kg beras bila `dalamBeras = true`); wajib WHEN hasil ≥ nisab.
- **SHALL** tarif = 10% WHEN tadah hujan/alami, 5% WHEN irigasi berbiaya.
- **SHALL** tidak ada syarat haul — zakat dihitung setiap panen.
- **SHALL** hasil dikembalikan dalam kg dan (bila harga per kg diberikan)
  dalam rupiah.

### R-05 Zakat Peternakan — kambing/domba

- **SHALL** nisab 40 ekor; di bawah 40 tidak wajib.
- **SHALL** 40–120 → 1 ekor; 121–200 → 2; 201–300 → 3; di atas 300
  tambah 1 ekor per kelipatan 100 (301–400 → 4, 401–500 → 5).
- **SHALL** syarat haul 1 tahun; belum haul = tidak wajib.

### R-06 Zakat Peternakan — sapi/kerbau

- **SHALL** nisab 30 ekor; tabel 30–129 mengikuti tabel klasik:
  30–39 → 1 tabi'; 40–59 → 1 musinnah; 60–69 → 2 tabi';
  70–79 → 1 musinnah + 1 tabi'; 80–89 → 2 musinnah; 90–99 → 3 tabi';
  100–109 → 2 tabi' + 1 musinnah; 110–119 → 2 musinnah + 1 tabi';
  120–129 → 3 musinnah (alternatif 4 tabi' dicantumkan di penjelasan).
- **SHALL** ≥ 130 ekor memakai dekomposisi 30/40: cari a, b ≥ 0 yang
  memaksimalkan 30a + 40b ≤ jumlah; bila seri, utamakan musinnah (b lebih besar).
  Contoh: 130 → 3 tabi' + 1 musinnah; 150 → 2 tabi' + 2 musinnah.

### R-07 Zakat Peternakan — unta

- **SHALL** nisab 5 ekor; tabel 5–120 mengikuti kitab Abu Bakar (HR Bukhari 1454):
  5–9 → 1 kambing; 10–14 → 2; 15–19 → 3; 20–24 → 4; 25–35 → 1 bintu makhad;
  36–45 → 1 bintu labun; 46–60 → 1 hiqqah; 61–75 → 1 jadza'ah;
  76–90 → 2 bintu labun; 91–120 → 2 hiqqah.
- **SHALL** 121–129 → 3 bintu labun; ≥ 130 memakai dekomposisi 40/50:
  cari a, b ≥ 0 yang memaksimalkan 40a + 50b ≤ jumlah; bila seri, utamakan
  hiqqah. Contoh: 130 → 1 hiqqah + 2 bintu labun; 150 → 3 hiqqah;
  200 → 4 hiqqah (alternatif 5 bintu labun dicantumkan di penjelasan).
- **SHALL** baris Wikipedia "130–139 → 1 hiqqah + 1 bintu labun" TIDAK dipakai
  (kesalahan salin; terverifikasi ke ilmiyyah.com, Ruangguru, Aswaja NU Center).

### R-08 Zakat Fitrah & Fidyah

- **SHALL** `fitrah(jumlahJiwa)` = 2,5 kg beras × jiwa, plus ekuivalen rupiah
  dari harga beras di config.
- **SHALL** `fidyah(jumlahHari)` = 0,75 kg beras (1 mud) × hari, plus rupiah.
- **SHALL** kedua fungsi menerima override berat/harga lewat config.

### R-09 Zakat usaha unggas/perikanan

- **SHALL** `unggasIkan(nilaiUsaha, sudahHaul)` memakai nisab 85 g emas,
  tarif 2,5% (diperlakukan seperti perdagangan).

### R-10 Konfigurasi & hasil

- **SHALL** `ZakatConfig` menyimpan harga emas/gram (default Rp 2.525.000,
  Antam 8 Des 2026), harga beras/kg (default Rp 16.750, PIHPS 8 Des 2026),
  nisab emas gram (default 85, bisa diubah mis. 77,5), dan berat fitrah/fidyah.
- **SHALL** harga perak TIDAK punya default — wajib diisi eksplisit saat
  memakai zakat perak (tidak ada harga perak terverifikasi saat build).
- **SHALL** setiap hasil (`ZakatResult`) membawa `wajib`, jumlah rupiah,
  jumlah barang + satuan (bila relevan), rincian hewan (bila ternak), dan
  `penjelasan` berbahasa Indonesia yang menyebut angka nisab & tarif.
- **SHALL** input negatif atau nol yang tidak masuk akal melempar
  `ArgumentError` dengan pesan jelas (bukan hasil diam-diam salah).
- **SHALL** daftar 8 asnaf tersedia sebagai konstanta dengan nama + penjelasan.

### R-11 Kualitas package

- **SHALL** zero dependency (hanya dev_dependencies `lints` + `test`).
- **SHALL** `dart test` hijau (target ≥ 60 test, semua batas tier ternak diuji).
- **SHALL** `dart analyze` tanpa error/warning.
- **SHALL** `dart pub publish --dry-run` lolos.
- **SHALL** example/ berisi program CLI kecil yang bisa dijalankan
  (`dart run example/main.dart`) dan mencetak contoh perhitungan nyata.
