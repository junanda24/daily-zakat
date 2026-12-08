# Design — daily_zakat

## Stack

- **Pure Dart** (SDK `^3.0.0`), zero dependency runtime. Alasan: logika
  deterministik, harus bisa dipakai di Flutter, server Dart, dan CLI tanpa
  membawa transitive dependency apa pun.
- Dev: `lints` (rekomendasi resmi) + `test` (package:test).
- Ikuti **Effective Dart** (penamaan, dokumentasi `///` di semua API publik,
  `ArgumentError` untuk input tidak valid).

## Struktur file (mirip daily_sholat, pola yang sudah terbukti)

```
lib/
  daily_zakat.dart        # barrel export (satu-satunya export publik)
  src/
    config.dart           # ZakatConfig + konstanta acuan
    nisab.dart            # konstanta nisab + helper nisab rupiah
    result.dart           # ZakatResult, HewanZakat
    format.dart           # formatRupiah()
    asnaf.dart            # 8 asnaf (konstanta)
    calculator.dart       # ZakatCalculator (semua metode hitung)
test/
  nisab_config_test.dart
  zakat_maal_test.dart
  zakat_profesi_perdagangan_test.dart
  zakat_pertanian_test.dart
  zakat_ternak_test.dart
  zakat_fitrah_fidyah_test.dart
example/
  main.dart               # CLI demo: 1 skenario per jenis zakat
```

## Desain API

```dart
final zakat = ZakatCalculator();                    // config default
final zakat = ZakatCalculator(config: ZakatConfig(hargaEmasPerGram: 2600000));

ZakatResult r = zakat.maal(totalHarta: 250_000_000, sudahHaul: true);
r.wajib            // true
r.jumlahRupiah     // 6250000
r.penjelasan       // "Harta Rp250.000.000 sudah mencapai nisab ..."
```

`ZakatResult` adalah value object immutable: `wajib`, `jumlahRupiah`,
`jumlahBarang` + `satuanBarang` (kg beras / ekor), `hewan` (daftar
`HewanZakat` untuk ternak), `penjelasan`, `rincian` (map angka mentah untuk
pemakai yang mau menampilkan breakdown sendiri).

## Algoritma ternak (inti package)

- **Kambing**: tier table + rumus `3 + ceil((n - 300) / 100)` untuk n > 300.
- **Sapi ≥ 130**: brute force kecil atas (a, b): maksimalkan `30a + 40b ≤ n`,
  seri → b (musinnah) terbesar. O(n) trivial, n realistis < 10.000.
  Tabel 30–129 di-hardcode sebagai daftar tier (sumber: Wikipedia/BAZNAS,
  cocok dengan dekomposisi — dicek di test).
- **Unta ≥ 121**: sama dengan (40, 50), seri → hiqqah terbesar.
  Tabel 5–120 di-hardcode; 121–129 → 3 bintu labun (cocok dengan
  dekomposisi 40×3 = 120).
- **Koreksi Wikipedia**: baris unta 130–139 di Wikipedia berbunyi
  "1 hiqqah + 1 bintu labun" (hanya menutup 90 ekor) — SALAH SALIN.
  Tiga sumber independen (ilmiyyah.com, Ruangguru, Aswaja NU Center Jatim)
  + dekomposisi hadis ("setiap 40 → bintu labun, setiap 50 → hiqqah")
  sepakat: **1 hiqqah + 2 bintu labun**. Package memakai yang benar dan
  mencatat koreksi ini di README.

## State

Tidak ada state global yang berubah: `ZakatCalculator` immutable (config
final). Semua metode murni (input → output). Ini sesuai sifat library:
pemakai boleh membuat banyak instance dengan config berbeda secara aman.

## Verifikasi

- `dart test` (target ≥ 60 test): semua batas tier (n−1, n, n+1 di setiap
  ambang), nisab maal/profesi/perdagangan/pertanian, fitrah/fidyah,
  error input negatif, dan contoh angka dari sumber (mis. 85 g × Rp2.525.000
  = Rp214.625.000).
- `dart analyze` bersih; `dart pub publish --dry-run` lolos.
- `dart run example/main.dart` mencetak hasil yang konsisten dengan test.
